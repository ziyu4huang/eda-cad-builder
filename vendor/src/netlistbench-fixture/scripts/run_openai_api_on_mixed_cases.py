#!/usr/bin/env python3

import argparse
import concurrent.futures
import json
import os
import random
import threading
import time
from http.client import RemoteDisconnected
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

try:
    from api_client import (
        infer_provider,
        get_default_api_url,
        get_api_key_from_env,
        call_api_with_retries as _call_api_with_retries,
    )
    from case_bucket import make_selected_case_entry
except ModuleNotFoundError:
    from scripts.api_client import (
        infer_provider,
        get_default_api_url,
        get_api_key_from_env,
        call_api_with_retries as _call_api_with_retries,
    )
    from scripts.case_bucket import make_selected_case_entry


DEFAULT_API_URL = "https://api.openai.com/v1/responses"


def _parse_bucket_quota(raw: str) -> dict[str, int]:
    quota: dict[str, int] = {}
    for item in raw.split(","):
        item = item.strip()
        if not item:
            continue
        k, v = item.split("=", 1)
        quota[k.strip()] = int(v.strip())
    return quota


def _select_by_quota(
    case_paths: list[Path],
    quota: dict[str, int],
    shuffle: bool,
    seed: int,
) -> list[Path]:
    from collections import defaultdict
    try:
        from case_bucket import infer_case_bucket
    except ModuleNotFoundError:
        from scripts.case_bucket import infer_case_bucket

    rng = random.Random(seed)
    buckets: dict[str, list[Path]] = defaultdict(list)
    for path in case_paths:
        case = json.loads(path.read_text(encoding="utf-8"))
        buckets[infer_case_bucket(case)].append(path)

    selected: list[Path] = []
    for bucket, limit in quota.items():
        pool = list(buckets.get(bucket, []))
        if shuffle:
            rng.shuffle(pool)
        else:
            pool.sort()
        selected.extend(pool[:limit])
    return selected

def strip_leading_star_comment_lines(spice_text: str) -> str:
    """
    SPICE uses '*' as a whole-line comment marker. Many generated cases include
    hinting header comments (e.g. case names, distractor annotations). For some
    runs we want the model to see only the executable netlist content.
    """
    out_lines: list[str] = []
    for line in spice_text.splitlines():
        if line.lstrip().startswith("*"):
            out_lines.append("")
        else:
            out_lines.append(line)
    return "\n".join(out_lines) + ("\n" if spice_text.endswith("\n") else "")


def load_case(case_json: Path) -> dict[str, Any]:
    return json.loads(case_json.read_text(encoding="utf-8"))


def read_text(path_str: str) -> str:
    return Path(path_str).read_text(encoding="utf-8")


def build_prompt(case: dict[str, Any], *, strip_hint_comments: bool) -> tuple[str, str, str, str]:
    family = case["family"]
    instruction = case["edit_intent"]["instruction"]

    if family == "netlist_basic_compound_edit_sequence":
        fmt = (case.get("source_artifact") or {}).get("format", "spice")
        source_text = read_text(case["source_artifact"]["path"])
        if fmt == "spice" and strip_hint_comments:
            source_text = strip_leading_star_comment_lines(source_text)

        if fmt == "pyspice":
            artifact_label = "PySpice-like circuit code"
            output_rule = "Return ONLY the full rewritten PySpice-like Python artifact."
            extension = ".py"
        elif fmt == "ir":
            artifact_label = "SPICE IR JSON"
            output_rule = "Return ONLY the full rewritten IR JSON artifact."
            extension = ".json"
        else:
            artifact_label = "SPICE netlist"
            output_rule = "Return ONLY the full rewritten SPICE netlist."
            extension = ".sp"

        system_instructions = (
            "You are solving a circuit edit benchmark task.\n"
            "Apply every requested edit in order to the provided artifact.\n"
            "Preserve all unrelated devices, nodes, parameters, and statements exactly when possible.\n"
            "Do not include explanations, markdown fences, or extra commentary.\n"
            f"{output_rule}\n"
        )
        user_input = f"Instruction:\n{instruction}\n\n{artifact_label}:\n{source_text}\n"
        return system_instructions, user_input, extension, f"mixed_compound_edit_{fmt}_v1"

    if family in {
        "netlist_equivalence_judgment_negative",
        "netlist_equivalence_judgment",
        "cross_representation_equivalence_judgment",
        "cross_representation_equivalence_judgment_isomorphic",
        "cross_representation_equivalence_judgment_spice_ir",
        "cross_representation_equivalence_judgment_pyspice_ir",
        "cross_representation_equivalence_judgment_spice_ir_isomorphic",
        "cross_representation_equivalence_judgment_pyspice_ir_isomorphic",
    }:
        fmt_a = (case.get("source_artifact") or {}).get("format", "spice")
        fmt_b = (case.get("expected_artifact") or {}).get("format", fmt_a)
        if fmt_a in {"pyspice", "ir"} or fmt_b in {"pyspice", "ir"} or fmt_a != fmt_b:
            instruction = "Are artifact A and artifact B equivalent descriptions of the same circuit? Answer only yes or no."
        a_text = read_text(case["source_artifact"]["path"])
        b_text = read_text(case["expected_artifact"]["path"])
        if fmt_a == "spice" and strip_hint_comments:
            a_text = strip_leading_star_comment_lines(a_text)
        if fmt_b == "spice" and strip_hint_comments:
            b_text = strip_leading_star_comment_lines(b_text)

        if fmt_a == "pyspice":
            a_label = "PySpice A"
        elif fmt_a == "ir":
            a_label = "IR A (spice_ir_v0 JSON)"
        else:
            a_label = "Netlist A"

        if fmt_b == "pyspice":
            b_label = "PySpice B"
        elif fmt_b == "ir":
            b_label = "IR B (spice_ir_v0 JSON)"
        else:
            b_label = "Netlist B"
        system_instructions = (
            "Judge whether A and B describe the same circuit (connectivity and "
            "parameters), not textual similarity. Device/node renaming and "
            "statement reordering are non-semantic.\n"
            "Answer ONLY yes or no. No punctuation, markdown, or explanation.\n"
        )
        user_input = f"Instruction:\n{instruction}\n\n{a_label}:\n{a_text}\n\n{b_label}:\n{b_text}\n"
        return system_instructions, user_input, ".txt", "mixed_equivalence_v2"

    if family == "netlist_difference_diagnosis":
        netlist_a = read_text(case["source_artifact"]["path"])
        netlist_b = read_text(case["expected_artifact"]["path"])
        if strip_hint_comments:
            netlist_a = strip_leading_star_comment_lines(netlist_a)
            netlist_b = strip_leading_star_comment_lines(netlist_b)
        system_instructions = (
            "You are solving a SPICE netlist comparison benchmark task.\n"
            "Return ONLY a JSON object with exactly these keys: difference_kind, target_device, target_field, expected_value, actual_value.\n"
            "difference_kind must be exactly one of: connection_mismatch, scalar_value_mismatch.\n"
            "target_field must be exactly one of: drain, gate, source, bulk, node1, node2, node_pos, node_neg, anode, cathode, value, w, l.\n"
            "target_device must exactly match a device name present in netlist B.\n"
            "Do not broaden the diagnosis beyond the requested fields.\n"
            "Do not include markdown fences, explanation, or any extra keys.\n"
        )
        user_input = f"Instruction:\n{instruction}\n\nNetlist A:\n{netlist_a}\n\nNetlist B:\n{netlist_b}\n"
        return system_instructions, user_input, ".json", "mixed_difference_diagnosis_v1"

    if family == "netlist_shuffled_diagnosis":
        netlist_a = read_text(case["source_artifact"]["path"])
        netlist_b = read_text(case["expected_artifact"]["path"])
        if strip_hint_comments:
            netlist_a = strip_leading_star_comment_lines(netlist_a)
            netlist_b = strip_leading_star_comment_lines(netlist_b)
        system_instructions = (
            "You are solving a SPICE netlist comparison benchmark task.\n"
            "Return ONLY a JSON object with keys reference_device, reference_statement, buggy_device, buggy_statement.\n"
            "Netlist B may rename devices, rename internal nodes, and reorder statements.\n"
            "Align the buggy statement in netlist B to its corresponding statement in netlist A.\n"
            "Do not include markdown fences, explanation, or extra keys unless necessary.\n"
        )
        user_input = f"Instruction:\n{instruction}\n\nNetlist A:\n{netlist_a}\n\nNetlist B:\n{netlist_b}\n"
        return system_instructions, user_input, ".json", "mixed_shuffled_diagnosis_v1"

    if family == "netlist_guided_fix":
        buggy_netlist = read_text(case["source_artifact"]["path"])
        targets = case.get("edit_intent", {}).get("structured_targets", [])
        reference_path = targets[0].get("reference_artifact_path") if targets else None
        if not reference_path:
            raise ValueError(f"guided_fix case {case['case_id']} is missing reference_artifact_path")
        reference_netlist = read_text(reference_path)
        if strip_hint_comments:
            buggy_netlist = strip_leading_star_comment_lines(buggy_netlist)
            reference_netlist = strip_leading_star_comment_lines(reference_netlist)
        system_instructions = (
            "You are solving a SPICE netlist repair benchmark task.\n"
            "Return ONLY the repaired full SPICE netlist for netlist B.\n"
            "Do not include code fences, explanations, or extra commentary.\n"
            "Preserve all unrelated statements.\n"
            "Use the reference only to identify the minimal repair.\n"
        )
        user_input = (
            f"Instruction:\n{instruction}\n\nReference netlist A:\n{reference_netlist}\n\n"
            f"Buggy netlist B:\n{buggy_netlist}\n"
        )
        return system_instructions, user_input, ".sp", "mixed_guided_fix_v1"

    if family == "netlist_shuffled_fix":
        buggy_netlist = read_text(case["source_artifact"]["path"])
        targets = case.get("edit_intent", {}).get("structured_targets", [])
        reference_path = targets[0].get("reference_artifact_path") if targets else None
        if not reference_path:
            raise ValueError(f"shuffled_fix case {case['case_id']} is missing reference_artifact_path")
        reference_netlist = read_text(reference_path)
        if strip_hint_comments:
            buggy_netlist = strip_leading_star_comment_lines(buggy_netlist)
            reference_netlist = strip_leading_star_comment_lines(reference_netlist)
        system_instructions = (
            "You are solving a SPICE netlist repair benchmark task.\n"
            "Return ONLY the repaired full SPICE netlist for shuffled netlist B.\n"
            "Do not include code fences, explanations, or extra commentary.\n"
            "Preserve shuffled naming and all unrelated statements.\n"
            "Do not rewrite shuffled netlist B into the surface form of reference netlist A.\n"
        )
        user_input = (
            f"Instruction:\n{instruction}\n\nReference netlist A:\n{reference_netlist}\n\n"
            f"Buggy shuffled netlist B:\n{buggy_netlist}\n"
        )
        return system_instructions, user_input, ".sp", "mixed_shuffled_fix_v1"

    raise ValueError(f"Unsupported mixed task family: {family}")


def extract_output_text(response: dict[str, Any]) -> str:
    """Legacy helper kept for backward compatibility (used by callers that still
    hold a raw OpenAI Responses API dict).  New code should use call_api_with_retries
    from api_client directly, which returns text already."""
    if isinstance(response.get("output_text"), str) and response["output_text"].strip():
        return response["output_text"].strip()

    parts: list[str] = []
    for item in response.get("output", []) or []:
        if not isinstance(item, dict):
            continue
        if item.get("type") != "message":
            continue
        for content in item.get("content", []) or []:
            if not isinstance(content, dict):
                continue
            if content.get("type") == "output_text" and isinstance(content.get("text"), str):
                parts.append(content["text"])
    return "".join(parts).strip()


def call_openai_responses(
    api_url: str,
    api_key: str,
    model: str,
    system_instructions: str,
    user_input: str,
    timeout_s: int,
    prompt_cache_key: str,
    prompt_cache_retention: str | None,
) -> dict[str, Any]:
    """Legacy — kept for backward compatibility.  Returns raw response dict."""
    payload = {
        "model": model,
        "instructions": system_instructions,
        "input": [
            {
                "type": "message",
                "role": "user",
                "content": [{"type": "input_text", "text": user_input}],
            }
        ],
        "temperature": 0,
        "prompt_cache_key": prompt_cache_key,
    }
    if prompt_cache_retention:
        payload["prompt_cache_retention"] = prompt_cache_retention
    data = json.dumps(payload).encode("utf-8")
    req = Request(
        api_url,
        data=data,
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    with urlopen(req, timeout=timeout_s) as resp:
        body = resp.read().decode("utf-8")
    return json.loads(body)


def call_with_retries(
    api_url: str,
    api_key: str,
    model: str,
    system_instructions: str,
    user_input: str,
    timeout_s: int,
    max_retries: int,
    prompt_cache_key: str,
    prompt_cache_retention: str | None,
) -> dict[str, Any]:
    """Legacy — kept for backward compatibility.  Returns raw response dict."""
    last_error: Exception | None = None
    for attempt in range(max_retries + 1):
        try:
            return call_openai_responses(
                api_url,
                api_key,
                model,
                system_instructions,
                user_input,
                timeout_s,
                prompt_cache_key,
                prompt_cache_retention,
            )
        except HTTPError as exc:
            if exc.code in {429, 500, 502, 503, 504}:
                last_error = exc
                time.sleep(min(30.0, 1.0 * (2**attempt)))
                continue
            raise
        except (URLError, TimeoutError, RemoteDisconnected) as exc:
            last_error = exc
            time.sleep(min(30.0, 1.0 * (2**attempt)))
            continue
    assert last_error is not None
    raise last_error


def main() -> int:
    parser = argparse.ArgumentParser(description="Run LLM API on mixed benchmark task cases and write raw model outputs.")
    parser.add_argument("--case-root", required=True, help="Directory containing case subdirectories.")
    parser.add_argument("--out-run-dir", required=True, help="Directory to write model outputs.")
    parser.add_argument("--max-cases", type=int, default=1000000, help="Maximum number of cases to run.")
    parser.add_argument(
        "--bucket-quota",
        default="",
        help="Fixed per-bucket case counts, e.g. simple=20,medium=30,complex=20. "
             "Overrides --max-cases for quota-based sampling. Shuffles within each bucket when --shuffle-cases is set.",
    )
    parser.add_argument("--model", default=os.environ.get("OPENAI_MODEL", ""), help="Model ID (default: $OPENAI_MODEL).")
    parser.add_argument(
        "--provider",
        default="",
        help=(
            "API provider: openai, openai_chat, anthropic, gemini, kimi, deepseek, qwen. "
            "Default: auto-detect from model name. "
            "openai=Responses API; openai_chat/kimi/deepseek/qwen=Chat Completions."
        ),
    )
    parser.add_argument("--api-url", default="", help="Override API endpoint URL. Auto-selected from provider if omitted.")
    parser.add_argument("--api-key", default="", help="API key. Auto-read from env var if omitted (OPENAI_API_KEY / ANTHROPIC_API_KEY / GEMINI_API_KEY / ...).")
    parser.add_argument("--timeout-s", type=int, default=120, help="Per-request timeout in seconds.")
    parser.add_argument("--max-retries", type=int, default=2, help="Retries for transient network/5xx/429 errors.")
    parser.add_argument("--sleep-s", type=float, default=0.0, help="Optional sleep between requests (sequential mode only).")
    parser.add_argument("--concurrency", type=int, default=1, help="Number of parallel API calls (default: 1 = sequential).")
    parser.add_argument(
        "--shuffle-cases",
        action="store_true",
        help="Shuffle case order before running (default keeps sorted order).",
    )
    parser.add_argument(
        "--shuffle-seed",
        type=int,
        default=0,
        help="Random seed used when --shuffle-cases is enabled.",
    )
    parser.add_argument(
        "--prompt-cache-retention",
        choices=["in_memory", "24h"],
        help="Optional Responses API prompt cache retention policy (OpenAI only).",
    )
    parser.add_argument(
        "--deepseek-thinking",
        choices=["disabled", "enabled"],
        default="disabled",
        help="DeepSeek thinking mode. Only sent for provider=deepseek.",
    )
    parser.add_argument(
        "--thinking",
        choices=["on", "off"],
        default=None,
        help="Cross-provider thinking switch (qwen/kimi/deepseek/etc). 'off' injects the "
             "provider-specific disable flag; omitted = provider default. Overrides --deepseek-thinking.",
    )
    parser.add_argument(
        "--keep-hint-comments",
        action="store_true",
        help="Keep whole-line '*' comments in netlists when sending them to the model (default strips hinting headers).",
    )
    args = parser.parse_args()

    model = args.model.strip()
    if not model:
        raise SystemExit("Model is empty. Set --model or OPENAI_MODEL.")

    provider = args.provider.strip() or infer_provider(model)
    api_key = args.api_key.strip() or get_api_key_from_env(provider)
    if not api_key:
        env_hint = {
            "anthropic": "ANTHROPIC_API_KEY",
            "gemini": "GEMINI_API_KEY",
            "kimi": "MOONSHOT_API_KEY",
            "moonshot": "MOONSHOT_API_KEY",
            "deepseek": "DEEPSEEK_API_KEY",
            "qwen": "DASHSCOPE_API_KEY",
        }.get(provider, "OPENAI_API_KEY")
        raise SystemExit(f"API key not set. Use --api-key or set {env_hint}.")

    api_url = args.api_url.strip() or get_default_api_url(provider)
    thinking_type = args.deepseek_thinking if provider == "deepseek" else None
    thinking_mode = args.thinking  # generic; None unless --thinking given

    case_root = Path(args.case_root)
    out_run_dir = Path(args.out_run_dir)
    out_run_dir.mkdir(parents=True, exist_ok=True)

    case_paths = sorted(case_root.glob("*/case.json"))
    if not case_paths:
        raise SystemExit(f"No case.json found under {case_root}")

    if args.bucket_quota.strip():
        quota = _parse_bucket_quota(args.bucket_quota)
        case_paths = _select_by_quota(case_paths, quota, args.shuffle_cases, args.shuffle_seed)
    elif args.shuffle_cases:
        rng = random.Random(args.shuffle_seed)
        rng.shuffle(case_paths)

    strip_hint_comments = not bool(args.keep_hint_comments)
    concurrency = max(1, args.concurrency)
    case_paths = case_paths[:args.max_cases]

    failures: list[dict[str, Any]] = []
    selected_cases: list[dict[str, Any]] = []
    selected_bucket_counts: dict[str, int] = {}
    ran = 0
    _lock = threading.Lock()

    def _process_case(case_json: Path) -> None:
        nonlocal ran
        case = load_case(case_json)
        case_id = case["case_id"]
        entry = make_selected_case_entry(case, case_json)

        with _lock:
            selected_cases.append(entry)
            bucket = str(entry["bucket"])
            selected_bucket_counts[bucket] = selected_bucket_counts.get(bucket, 0) + 1

        try:
            system_instructions, user_input, extension, prompt_cache_key = build_prompt(
                case, strip_hint_comments=strip_hint_comments
            )
        except (ValueError, KeyError) as exc:
            with _lock:
                failures.append({"case_id": case_id, "error": "BuildPromptError", "details": str(exc)})
                ran += 1
            return

        out_path = out_run_dir / f"{case_id}{extension}"
        if out_path.exists():
            with _lock:
                ran += 1
            return

        try:
            output_text = _call_api_with_retries(
                provider,
                api_url=api_url,
                api_key=api_key,
                model=model,
                system=system_instructions,
                user=user_input,
                timeout_s=args.timeout_s,
                max_retries=args.max_retries,
                prompt_cache_key=prompt_cache_key,
                prompt_cache_retention=args.prompt_cache_retention,
                thinking_type=thinking_type,
                thinking_mode=thinking_mode,
            )
        except HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace") if exc.fp else str(exc)
            with _lock:
                failures.append({"case_id": case_id, "error": f"HTTPError {exc.code}", "details": body})
                ran += 1
            return
        except (URLError, TimeoutError, RemoteDisconnected) as exc:
            with _lock:
                failures.append({"case_id": case_id, "error": "NetworkError", "details": str(exc)})
                ran += 1
            return

        if not output_text:
            with _lock:
                failures.append({"case_id": case_id, "error": "EmptyOutput", "details": {}})
                ran += 1
            return

        out_path.write_text(output_text + ("\n" if not output_text.endswith("\n") else ""), encoding="utf-8")
        with _lock:
            ran += 1

    if concurrency == 1:
        for cp in case_paths:
            _process_case(cp)
            if args.sleep_s:
                time.sleep(args.sleep_s)
    else:
        total = len(case_paths)
        print(f"[concurrent] {total} cases, concurrency={concurrency}", flush=True)
        with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as executor:
            futs = {executor.submit(_process_case, cp): cp for cp in case_paths}
            done = 0
            for fut in concurrent.futures.as_completed(futs):
                fut.result()
                done += 1
                if done % max(1, total // 10) == 0 or done == total:
                    print(f"  {done}/{total} done ({len(failures)} failures so far)", flush=True)

    (out_run_dir / "metadata.json").write_text(
        json.dumps(
            {
                "case_root": str(case_root),
                "model": model,
                "provider": provider,
                "api_url": api_url,
                "max_cases": args.max_cases,
                "max_retries": args.max_retries,
                "prompt_cache_retention": args.prompt_cache_retention,
                "deepseek_thinking": thinking_type,
                "thinking_mode": thinking_mode,
                "shuffle_cases": bool(args.shuffle_cases),
                "shuffle_seed": args.shuffle_seed if args.shuffle_cases else None,
                "prompt_view": {"strip_leading_star_comment_lines": strip_hint_comments},
                "selected_bucket_counts": selected_bucket_counts,
                "selected_cases": selected_cases,
                "failures": failures,
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    print(json.dumps({"out_run_dir": str(out_run_dir), "ran_cases": ran, "failures": len(failures)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
