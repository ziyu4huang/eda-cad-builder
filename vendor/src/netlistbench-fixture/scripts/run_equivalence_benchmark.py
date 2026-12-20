#!/usr/bin/env python3

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path

from eval_equivalence_label import evaluate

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
    matches = list(case_root.glob("*/case.json"))
    for path in matches:
        case = load_case(path)
        if case["case_id"] == case_id:
            return path
    raise FileNotFoundError(f"No case.json found for case_id={case_id}")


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


def build_run_record(run_id: str, run_dir: Path, results: list[dict], started_at: str, finished_at: str) -> dict:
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
        "run_dir": str(run_dir),
        "started_at": started_at,
        "finished_at": finished_at,
        "results": [
            {
                "case_id": result["case_id"],
                "case_path": result["case_path"],
                "output_path": result["output_path"],
                "pass": result["oracle_result"]["pass"],
                "oracle_result": result["oracle_result"],
            }
            for result in results
        ],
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
    failures = [
        {
            "case_id": result["case_id"],
            "diagnostics": result["oracle_result"]["diagnostics"],
        }
        for result in run_record["results"]
        if not result["pass"]
    ]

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
        "failures": failures,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Batch-evaluate a run directory of yes/no outputs for equivalence_judgment cases.")
    parser.add_argument("run_dir", help="Directory containing model outputs")
    parser.add_argument("--case-root", default="benchmark/cases/generated_equivalence_judgment_check", help="Root directory containing case subdirectories")
    parser.add_argument("--case", help="Optional path to a single case.json when evaluating a single output file")
    parser.add_argument("--run-id", help="Optional explicit run ID; defaults to run_dir name")
    parser.add_argument("--pretty", action="store_true", help="Pretty-print run/report JSON files")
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
        oracle_result = evaluate(case_path, output_path)
        results.append(
            {
            "case_id": case["case_id"],
            "benchmark_version": case["benchmark_version"],
            "case_path": str(case_path),
            "output_path": str(output_path),
            "oracle_result": oracle_result,
            }
        )

    finished_at = now_iso()
    run_record = build_run_record(run_id, run_dir, results, started_at, finished_at)
    report = build_report(run_record)

    indent = 2 if args.pretty else None
    (run_dir / "run.json").write_text(json.dumps(run_record, indent=indent) + "\n", encoding="utf-8")
    (run_dir / "report.json").write_text(json.dumps(report, indent=indent) + "\n", encoding="utf-8")

    print(json.dumps({"run_path": str(run_dir / "run.json"), "report_path": str(run_dir / "report.json")}, indent=indent))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
