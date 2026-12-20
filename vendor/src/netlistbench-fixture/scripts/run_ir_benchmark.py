#!/usr/bin/env python3

import argparse
import difflib
import json
from datetime import datetime, timezone
from pathlib import Path

from eval_ir_match import evaluate

try:
    from case_bucket import infer_bucket_from_case_id
except ModuleNotFoundError:
    from scripts.case_bucket import infer_bucket_from_case_id


IGNORED_SUFFIXES = {
    ".Zone.Identifier",
    ":Zone.Identifier",
}


def now_iso() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def load_case(case_path: Path) -> dict:
    with case_path.open("r", encoding="utf-8") as f:
        return json.load(f)


def find_case_path(case_root: Path, case_id: str) -> Path:
    matches = list(case_root.glob(f"*/case.json"))
    for path in matches:
        case = load_case(path)
        if case["case_id"] == case_id:
            return path
    raise FileNotFoundError(f"No case.json found for case_id={case_id}")

def _truncate(text: str, max_chars: int) -> str:
    if max_chars <= 0:
        return ""
    if len(text) <= max_chars:
        return text
    return text[:max_chars] + "\n...<truncated>...\n"


def _read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="replace")


def _build_edit_prompt_v1(case: dict, source_text: str) -> str:
    instruction = case.get("edit_intent", {}).get("instruction", "")
    system_instructions = (
        "You are solving a SPICE netlist editing benchmark task.\n"
        "Return ONLY the final SPICE netlist text.\n"
        "Do not include code fences, explanations, or extra commentary.\n"
        "Preserve all statements not explicitly requested to change.\n"
    )
    user_input = f"Instruction:\n{instruction}\n\nSource netlist:\n{source_text}\n"
    return system_instructions + "\n" + user_input


def _write_failure_context_files(
    *,
    run_dir: Path,
    case: dict,
    case_id: str,
    output_path: Path,
    preview_chars: int,
    diff_max_lines: int,
) -> dict:
    ctx_dir = run_dir / "_failure_context"
    ctx_dir.mkdir(parents=True, exist_ok=True)

    instruction = case.get("edit_intent", {}).get("instruction", "")
    source_artifact_path = Path(case["source_artifact"]["path"])
    expected_artifact_path = Path(case["expected_artifact"]["path"])

    source_text = _read_text(source_artifact_path)
    expected_text = _read_text(expected_artifact_path)
    output_text = _read_text(output_path)

    prompt_text = _build_edit_prompt_v1(case, source_text)
    prompt_path = ctx_dir / f"{case_id}.prompt.txt"
    prompt_path.write_text(prompt_text, encoding="utf-8")

    diff_lines = list(
        difflib.unified_diff(
            expected_text.splitlines(keepends=True),
            output_text.splitlines(keepends=True),
            fromfile=str(expected_artifact_path),
            tofile=str(output_path),
        )
    )
    if diff_max_lines > 0:
        diff_lines = diff_lines[:diff_max_lines]
    diff_text = "".join(diff_lines)
    diff_path = ctx_dir / f"{case_id}.diff.patch"
    diff_path.write_text(diff_text, encoding="utf-8")

    return {
        "instruction": instruction,
        "prompt_path": str(prompt_path),
        "prompt_preview": _truncate(prompt_text, preview_chars),
        "source_artifact_path": str(source_artifact_path),
        "expected_artifact_path": str(expected_artifact_path),
        "diff_path": str(diff_path),
        "diff_preview": _truncate(diff_text, preview_chars),
        "output_preview": _truncate(output_text, preview_chars),
    }


def discover_outputs(run_dir: Path, case_root: Path, explicit_case: Path | None) -> list[tuple[Path, Path]]:
    files = [
        path for path in sorted(run_dir.iterdir())
        if path.is_file()
        and path.name not in {"run.json", "report.json", "metadata.json"}
        and not any(path.name.endswith(suffix) for suffix in IGNORED_SUFFIXES)
    ]

    if explicit_case is not None:
        if len(files) != 1:
            raise ValueError("With --case, run_dir must contain exactly one candidate output file.")
        return [(explicit_case, files[0])]

    pairs: list[tuple[Path, Path]] = []
    for output_path in files:
        case_id = output_path.stem
        case_path = find_case_path(case_root, case_id)
        pairs.append((case_path, output_path))
    if not pairs:
        raise ValueError("No candidate output files found in run_dir.")
    return pairs


def build_run_record(run_id: str, run_dir: Path, output_format: str, results: list[dict], started_at: str, finished_at: str) -> dict:
    benchmark_versions = {result["benchmark_version"] for result in results}
    oracle_versions = {result["oracle_result"]["oracle_version"] for result in results}
    if len(benchmark_versions) != 1:
        raise ValueError("Run spans multiple benchmark versions; split into separate runs.")
    if len(oracle_versions) != 1:
        raise ValueError("Run spans multiple oracle versions; split into separate runs.")

    return {
        "run_id": run_id,
        "benchmark_version": benchmark_versions.pop(),
        "oracle_version": oracle_versions.pop(),
        "output_format": output_format,
        "run_dir": str(run_dir),
        "started_at": started_at,
        "finished_at": finished_at,
        "results": [
            {
                "case_id": result["case_id"],
                "case_path": result["case_path"],
                "output_path": result["output_path"],
                "pass": result["oracle_result"]["pass"],
                "oracle_result": result["oracle_result"]
            }
            for result in results
        ]
    }


def _build_bucket_summary(results: list[dict]) -> dict:
    buckets: dict[str, dict] = {}
    for r in results:
        b = infer_bucket_from_case_id(r["case_id"])
        if b not in buckets:
            buckets[b] = {"total": 0, "passed": 0, "failed": 0, "pass_rate": 0.0}
        buckets[b]["total"] += 1
        if r["pass"]:
            buckets[b]["passed"] += 1
        else:
            buckets[b]["failed"] += 1
    for b in buckets:
        t = buckets[b]["total"]
        buckets[b]["pass_rate"] = round(buckets[b]["passed"] / t, 4) if t else 0.0
    return buckets


def build_report(run_record: dict) -> dict:
    total = len(run_record["results"])
    passed = sum(1 for result in run_record["results"] if result["pass"])
    failed = total - passed
    failures = []
    for result in run_record["results"]:
        if result["pass"]:
            continue
        diagnostics = result["oracle_result"]["diagnostics"]
        entry = {
            "case_id": result["case_id"],
            "diagnostics": diagnostics,
        }
        # For compound cases, surface a minimal "first failing step index" hint.
        first_failed = None
        for diag in diagnostics:
            if not isinstance(diag, dict):
                continue
            if diag.get("code") != "COMPOUND_STEP_HINT":
                continue
            details = diag.get("details", {})
            if isinstance(details, dict):
                first_failed = details.get("first_failed_step_index")
            break
        if first_failed is not None:
            entry["compound_first_failed_step_index"] = first_failed
        failures.append(entry)

    bucket_summary = _build_bucket_summary(run_record["results"])
    return {
        "report_id": f"{run_record['run_id']}.report",
        "report_version": "0.1.0",
        "run_id": run_record["run_id"],
        "benchmark_version": run_record["benchmark_version"],
        "summary": {
            "total_cases": total,
            "passed_cases": passed,
            "failed_cases": failed,
            "pass_rate": (passed / total) if total else 0.0,
            "bucket_summary": bucket_summary,
        },
        "failures": failures
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Batch-evaluate a run directory by converting outputs to IR and comparing them.")
    parser.add_argument("run_dir", help="Directory containing model outputs")
    parser.add_argument("--case-root", default="benchmark/cases/netlist", help="Root directory containing case subdirectories")
    parser.add_argument("--output-format", choices=["spice", "pyspice", "ir"], required=True, help="Format of the model output files")
    parser.add_argument("--case", help="Optional path to a single case.json when evaluating a single output file")
    parser.add_argument("--run-id", help="Optional explicit run ID; defaults to run_dir name")
    parser.add_argument("--pretty", action="store_true", help="Pretty-print run/report JSON files")
    parser.add_argument(
        "--include-failure-context",
        action="store_true",
        help="For failing cases, write prompt/diff artifacts under run_dir/_failure_context and reference them from report.json.",
    )
    parser.add_argument("--failure-preview-chars", type=int, default=4000, help="Max characters to inline in report.json previews.")
    parser.add_argument("--failure-diff-max-lines", type=int, default=200, help="Max unified diff lines to write per failure.")
    args = parser.parse_args()

    run_dir = Path(args.run_dir)
    case_root = Path(args.case_root)
    explicit_case = Path(args.case) if args.case else None
    run_id = args.run_id or run_dir.name

    started_at = now_iso()
    pairs = discover_outputs(run_dir, case_root, explicit_case)

    results: list[dict] = []
    for case_path, output_path in pairs:
        case = load_case(case_path)
        oracle_result = evaluate(case_path, output_path, args.output_format, None)
        entry = {
            "case_id": case["case_id"],
            "benchmark_version": case["benchmark_version"],
            "case_path": str(case_path),
            "output_path": str(output_path),
            "oracle_result": oracle_result,
        }
        if args.include_failure_context and not oracle_result.get("pass", False):
            try:
                entry["failure_context"] = _write_failure_context_files(
                    run_dir=run_dir,
                    case=case,
                    case_id=case["case_id"],
                    output_path=output_path,
                    preview_chars=args.failure_preview_chars,
                    diff_max_lines=args.failure_diff_max_lines,
                )
            except Exception as exc:  # pragma: no cover
                entry["failure_context"] = {
                    "error": "failure_context_generation_failed",
                    "details": str(exc),
                }
        results.append(entry)

    finished_at = now_iso()
    run_record = build_run_record(run_id, run_dir, args.output_format, results, started_at, finished_at)
    report = build_report(run_record)
    if args.include_failure_context and report.get("failures"):
        # Enrich the report failures with context pulled from the local results
        # list (run.json remains schema-minimal).
        ctx_by_case_id = {result["case_id"]: result.get("failure_context") for result in results}
        path_by_case_id = {result["case_id"]: (result.get("case_path"), result.get("output_path")) for result in results}
        for failure in report["failures"]:
            case_id = failure["case_id"]
            case_path, output_path = path_by_case_id.get(case_id, (None, None))
            if case_path:
                failure["case_path"] = case_path
            if output_path:
                failure["output_path"] = output_path
            ctx = ctx_by_case_id.get(case_id)
            if isinstance(ctx, dict):
                failure["context"] = ctx

    indent = 2 if args.pretty else None
    (run_dir / "run.json").write_text(json.dumps(run_record, indent=indent) + "\n", encoding="utf-8")
    (run_dir / "report.json").write_text(json.dumps(report, indent=indent) + "\n", encoding="utf-8")

    print(json.dumps({"run_path": str(run_dir / "run.json"), "report_path": str(run_dir / "report.json")}, indent=indent))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
