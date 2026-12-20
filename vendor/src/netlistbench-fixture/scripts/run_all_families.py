#!/usr/bin/env python3
"""
run_all_families.py — batch API runner across multiple case-set directories.

Discovers every family case-set directory under a cases root (each one
contains a cases/ sub-directory with individual case.json files), then
runs the LLM API evaluation on each one.

Supports OpenAI, Anthropic (Claude), Google Gemini, Kimi (Moonshot),
DeepSeek, Qwen, and any other OpenAI-compatible service.

Usage:
    # Run all families with GPT-4o (auto-detected as openai provider)
    python3 scripts/run_all_families.py \
        --cases-root benchmark/cases/cases_v1 \
        --out-run-dir runs/my_run \
        --model gpt-4o

    # Run with Claude (auto-detected as anthropic)
    ANTHROPIC_API_KEY=sk-... python3 scripts/run_all_families.py \
        --cases-root benchmark/cases/cases_v1 \
        --out-run-dir runs/claude_run \
        --model claude-opus-4-5

    # Run with Gemini
    GEMINI_API_KEY=... python3 scripts/run_all_families.py \
        --cases-root benchmark/cases/cases_v1 \
        --out-run-dir runs/gemini_run \
        --model gemini-2.0-flash

    # Run with Kimi
    MOONSHOT_API_KEY=... python3 scripts/run_all_families.py \
        --cases-root benchmark/cases/cases_v1 \
        --out-run-dir runs/kimi_run \
        --model moonshot-v1-8k

    # Run only specific families (substring match on directory name)
    python3 scripts/run_all_families.py \
        --cases-root benchmark/cases/cases_v1 \
        --out-run-dir runs/my_run \
        --model gpt-4o \
        --families subckt_extract,subckt_inline_expand,parameter_edit

    # Skip already-completed families (outputs already in out-run-dir)
    python3 scripts/run_all_families.py ... --skip-done

Provider auto-detection (from model name prefix):
    gpt-*           → openai  (Responses API)
    claude-*        → anthropic
    gemini-*        → gemini
    moonshot-*/kimi-* → openai_chat  (Moonshot AI)
    deepseek-*      → openai_chat
    qwen-*          → openai_chat
    (others)        → openai_chat  (generic Chat Completions fallback)

Environment variables:
    OPENAI_API_KEY      for openai / openai_chat
    ANTHROPIC_API_KEY   for anthropic (claude-*)
    GEMINI_API_KEY      for gemini
    MOONSHOT_API_KEY    for kimi / moonshot-*
    DEEPSEEK_API_KEY    for deepseek-*
    DASHSCOPE_API_KEY   for qwen-*
    OPENAI_MODEL        default model if --model not given
"""

from __future__ import annotations

import argparse
import concurrent.futures
import json
import os
import random
import sys
import threading
import time
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from http.client import RemoteDisconnected

try:
    from run_openai_api_on_cases import build_prompt as build_edit_prompt
    from run_openai_api_on_mixed_cases import load_case, build_prompt as build_mixed_prompt
    from case_bucket import make_selected_case_entry
    from api_client import (
        infer_provider,
        get_default_api_url,
        get_api_key_from_env,
        call_api_with_retries as _call_api_with_retries,
    )
except ModuleNotFoundError:
    from scripts.run_openai_api_on_cases import build_prompt as build_edit_prompt
    from scripts.run_openai_api_on_mixed_cases import load_case, build_prompt as build_mixed_prompt
    from scripts.case_bucket import make_selected_case_entry
    from scripts.api_client import (
        infer_provider,
        get_default_api_url,
        get_api_key_from_env,
        call_api_with_retries as _call_api_with_retries,
    )


_TEMP_DISABLED_FAMILIES = {
    "subckt_port_add",
    "subckt_port_delete",
    "subckt_port_promote",
    "subckt_interface_compound_2step",
    "subckt_interface_compound_3step",
    # subckt_extract: corpus has dangling top-level I/O nodes (Vinn/Vinp/Voutn/Voutp/bias),
    # so port inference from flat connectivity diverges from the original design-intent
    # port list used to build expected.sp. Disabled pending corpus augmentation or oracle
    # relaxation. See conversation 2026-05-21.
    "subckt_extract",
}


def _is_equivalence_case(case: dict[str, Any]) -> bool:
    return "equivalence_judgment" in str(case.get("family", ""))


def _is_equivalence_family_dir(family_dir: Path) -> bool:
    return "equivalence_judgment" in family_dir.name


def _read_text(path_str: str) -> str:
    return Path(path_str).read_text(encoding="utf-8")


def _build_case_prompt(
    case: dict[str, Any],
    *,
    strip_hint_comments: bool,
    representation: str = "spice",
) -> tuple[str, str, str, str]:
    if _is_equivalence_case(case):
        return build_mixed_prompt(case, strip_hint_comments=strip_hint_comments)

    source_path = (case.get("source_artifact") or {}).get("path")
    if not source_path:
        raise ValueError(f"case {case.get('case_id', '<unknown>')} is missing source_artifact.path")
    source_text = _read_text(source_path)
    system_instructions, user_input = build_edit_prompt(
        case,
        source_text,
        strip_hint_comments=strip_hint_comments,
        representation=representation,
    )
    extension = ".py" if representation == "pyspice" else ".sp"
    return system_instructions, user_input, extension, "netlist_edit_v1"


def _discover_family_dirs(cases_root: Path) -> list[Path]:
    """
    Return sorted list of family case-set directories that contain a
    cases/ sub-directory with at least one case.json file.
    """
    result: list[Path] = []
    for entry in sorted(cases_root.iterdir()):
        if not entry.is_dir():
            continue
        if entry.name in _TEMP_DISABLED_FAMILIES:
            continue
        cases_sub = entry / "cases"
        if cases_sub.is_dir() and any(cases_sub.rglob("case.json")):
            result.append(entry)
    return result


def _filter_families(
    dirs: list[Path], patterns: list[str]
) -> list[Path]:
    """Keep dirs whose name contains any of the given substrings."""
    if not patterns:
        return dirs
    return [d for d in dirs if any(p in d.name for p in patterns)]


def _run_family(
    family_dir: Path,
    out_family_dir: Path,
    *,
    provider: str,
    model: str,
    api_url: str,
    api_key: str,
    timeout_s: int,
    max_retries: int,
    sleep_s: float,
    max_cases: int,
    strip_hint_comments: bool,
    prompt_cache_retention: str | None,
    shuffle_cases: bool,
    shuffle_seed: int,
    thinking_type: str | None,
    thinking_mode: str | None = None,
    concurrency: int = 1,
    representation: str = "spice",
) -> dict[str, Any]:
    """
    Run one family case-set.  Returns a stats dict with ran/skipped/failures.
    """
    out_family_dir.mkdir(parents=True, exist_ok=True)
    case_root = family_dir / "cases"
    case_paths = sorted(case_root.rglob("case.json"))
    shuffle_applied = shuffle_cases and _is_equivalence_family_dir(family_dir)
    if shuffle_applied:
        rng = random.Random(f"{shuffle_seed}:{family_dir.name}")
        rng.shuffle(case_paths)

    case_paths = case_paths[:max_cases]

    ran = 0
    skipped = 0
    failures: list[dict] = []
    truncation_warnings: list[dict] = []
    selected_cases: list[dict[str, Any]] = []
    selected_bucket_counts: dict[str, int] = {}
    _lock = threading.Lock()

    def _process_one(case_json: Path) -> None:
        nonlocal ran, skipped
        case = load_case(case_json)
        case_id = case["case_id"]
        entry = make_selected_case_entry(case, case_json)

        with _lock:
            selected_cases.append(entry)
            bucket = str(entry["bucket"])
            selected_bucket_counts[bucket] = selected_bucket_counts.get(bucket, 0) + 1

        try:
            system_instructions, user_input, extension, prompt_cache_key = _build_case_prompt(
                case, strip_hint_comments=strip_hint_comments, representation=representation
            )
        except (ValueError, KeyError) as exc:
            with _lock:
                failures.append({"case_id": case_id, "error": "BuildPromptError", "details": str(exc)})
                ran += 1
            return

        out_path = out_family_dir / f"{case_id}{extension}"
        if out_path.exists():
            with _lock:
                skipped += 1
            return

        try:
            output_text = _call_api_with_retries(
                provider,
                api_url=api_url,
                api_key=api_key,
                model=model,
                system=system_instructions,
                user=user_input,
                timeout_s=timeout_s,
                max_retries=max_retries,
                prompt_cache_key=prompt_cache_key,
                prompt_cache_retention=prompt_cache_retention,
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
        except Exception as exc:
            with _lock:
                failures.append({"case_id": case_id, "error": f"UnexpectedError:{type(exc).__name__}", "details": str(exc)})
                ran += 1
            return

        if not output_text:
            with _lock:
                failures.append({"case_id": case_id, "error": "EmptyOutput", "details": {}})
                ran += 1
            return

        out_path.write_text(
            output_text + ("\n" if not output_text.endswith("\n") else ""),
            encoding="utf-8",
        )
        # Detect likely truncated netlist edits: .sp output without .end
        if extension == ".sp" and ".end" not in output_text.lower():
            with _lock:
                truncation_warnings.append({
                    "case_id": case_id,
                    "output_bytes": len(output_text),
                    "reason": "missing_dot_end",
                })
        with _lock:
            ran += 1

    if concurrency <= 1:
        for cp in case_paths:
            _process_one(cp)
            if sleep_s:
                time.sleep(sleep_s)
    else:
        with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as executor:
            futs = {executor.submit(_process_one, cp): cp for cp in case_paths}
            done = 0
            total = len(case_paths)
            for fut in concurrent.futures.as_completed(futs):
                fut.result()
                done += 1
                if done % max(1, total // 5) == 0 or done == total:
                    print(
                        f"    {family_dir.name}: {done}/{total} done"
                        f" (ran={ran} skip={skipped} fail={len(failures)})",
                        file=sys.stderr, flush=True,
                    )

    return {
        "family_dir": family_dir.name,
        "ran": ran,
        "skipped_existing": skipped,
        "failures": len(failures),
        "failure_details": failures,
        "truncation_warnings": truncation_warnings,
        "shuffle_applied": shuffle_applied,
        "selected_bucket_counts": selected_bucket_counts,
        "selected_cases": selected_cases,
    }


def _run_flat(
    family_specs: list[tuple[Path, Path]],
    *,
    provider: str,
    model: str,
    api_url: str,
    api_key: str,
    timeout_s: int,
    max_retries: int,
    sleep_s: float,
    max_cases: int,
    strip_hint_comments: bool,
    prompt_cache_retention: str | None,
    shuffle_cases: bool,
    shuffle_seed: int,
    thinking_type: str | None,
    thinking_mode: str | None,
    concurrency: int,
    representation: str,
) -> list[dict[str, Any]]:
    """Flat-concurrency mode: discover all cases across families, then run
    them through a single ThreadPoolExecutor. This eliminates the
    per-family barrier of the default sequential-family loop and lets edit
    runs match recognition-runner-style throughput.

    family_specs is a list of (family_dir, out_family_dir). Returns one
    stats dict per family, schema identical to _run_family's return.
    """
    # Per-family bookkeeping
    fam_state: dict[str, dict] = {}
    _lock = threading.Lock()

    # Gather all tasks: (case_json, family_dir, out_family_dir)
    tasks: list[tuple[Path, Path, Path]] = []
    for family_dir, out_family_dir in family_specs:
        out_family_dir.mkdir(parents=True, exist_ok=True)
        case_root = family_dir / "cases"
        case_paths = sorted(case_root.rglob("case.json"))
        shuffle_applied = shuffle_cases and _is_equivalence_family_dir(family_dir)
        if shuffle_applied:
            rng = random.Random(f"{shuffle_seed}:{family_dir.name}")
            rng.shuffle(case_paths)
        case_paths = case_paths[:max_cases]

        fam_state[family_dir.name] = {
            "family_dir": family_dir.name,
            "ran": 0,
            "skipped_existing": 0,
            "failures": [],
            "truncation_warnings": [],
            "shuffle_applied": shuffle_applied,
            "selected_bucket_counts": {},
            "selected_cases": [],
        }
        for cp in case_paths:
            tasks.append((cp, family_dir, out_family_dir))

    def _process_one(task: tuple[Path, Path, Path]) -> None:
        case_json, family_dir, out_family_dir = task
        case = load_case(case_json)
        case_id = case["case_id"]
        st = fam_state[family_dir.name]
        entry = make_selected_case_entry(case, case_json)
        with _lock:
            st["selected_cases"].append(entry)
            bucket = str(entry["bucket"])
            st["selected_bucket_counts"][bucket] = st["selected_bucket_counts"].get(bucket, 0) + 1

        try:
            system_instructions, user_input, extension, prompt_cache_key = _build_case_prompt(
                case, strip_hint_comments=strip_hint_comments, representation=representation
            )
        except (ValueError, KeyError) as exc:
            with _lock:
                st["failures"].append({"case_id": case_id, "error": "BuildPromptError", "details": str(exc)})
                st["ran"] += 1
            return

        out_path = out_family_dir / f"{case_id}{extension}"
        if out_path.exists():
            with _lock:
                st["skipped_existing"] += 1
            return

        try:
            output_text = _call_api_with_retries(
                provider, api_url=api_url, api_key=api_key, model=model,
                system=system_instructions, user=user_input,
                timeout_s=timeout_s, max_retries=max_retries,
                prompt_cache_key=prompt_cache_key,
                prompt_cache_retention=prompt_cache_retention,
                thinking_type=thinking_type,
                thinking_mode=thinking_mode,
            )
        except HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace") if exc.fp else str(exc)
            with _lock:
                st["failures"].append({"case_id": case_id, "error": f"HTTPError {exc.code}", "details": body})
                st["ran"] += 1
            return
        except (URLError, TimeoutError, RemoteDisconnected) as exc:
            with _lock:
                st["failures"].append({"case_id": case_id, "error": "NetworkError", "details": str(exc)})
                st["ran"] += 1
            return
        except Exception as exc:
            with _lock:
                st["failures"].append({"case_id": case_id, "error": f"UnexpectedError:{type(exc).__name__}", "details": str(exc)})
                st["ran"] += 1
            return

        if not output_text:
            with _lock:
                st["failures"].append({"case_id": case_id, "error": "EmptyOutput", "details": {}})
                st["ran"] += 1
            return

        out_path.write_text(
            output_text + ("\n" if not output_text.endswith("\n") else ""),
            encoding="utf-8",
        )
        if extension == ".sp" and ".end" not in output_text.lower():
            with _lock:
                st["truncation_warnings"].append({
                    "case_id": case_id,
                    "output_bytes": len(output_text),
                    "reason": "missing_dot_end",
                })
        with _lock:
            st["ran"] += 1

    total = len(tasks)
    print(f"[FLAT] {total} cases across {len(family_specs)} families @ concurrency={concurrency}",
          file=sys.stderr, flush=True)
    t0 = time.time()
    with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as executor:
        futs = [executor.submit(_process_one, t) for t in tasks]
        done = 0
        for fut in concurrent.futures.as_completed(futs):
            fut.result()
            done += 1
            if done % max(1, total // 20) == 0 or done == total:
                ran_total = sum(s["ran"] for s in fam_state.values())
                skipped_total = sum(s["skipped_existing"] for s in fam_state.values())
                fail_total = sum(len(s["failures"]) for s in fam_state.values())
                elapsed = time.time() - t0
                print(f"  [{done}/{total}] ran={ran_total} skip={skipped_total} fail={fail_total} elapsed={elapsed:.0f}s",
                      file=sys.stderr, flush=True)

    # Finalize: convert failures list-length to count + keep details
    stats_list = []
    for fam_name, st in fam_state.items():
        stats_list.append({
            "family_dir": fam_name,
            "ran": st["ran"],
            "skipped_existing": st["skipped_existing"],
            "failures": len(st["failures"]),
            "failure_details": st["failures"],
            "truncation_warnings": st["truncation_warnings"],
            "shuffle_applied": st["shuffle_applied"],
            "selected_bucket_counts": st["selected_bucket_counts"],
            "selected_cases": st["selected_cases"],
        })
    return stats_list


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Run OpenAI API evaluation across multiple benchmark family case-set directories."
    )
    parser.add_argument("--cases-root", required=True, help="Root directory containing family case-set sub-directories.")
    parser.add_argument("--out-run-dir", required=True, help="Root output directory; each family gets a sub-directory.")
    parser.add_argument("--model", default=os.environ.get("OPENAI_MODEL", ""), help="Model ID.")
    parser.add_argument(
        "--provider",
        default="",
        help=(
            "API provider: openai, openai_chat, anthropic, gemini, kimi, deepseek, qwen. "
            "Default: auto-detect from model name prefix."
        ),
    )
    parser.add_argument("--api-url", default="", help="Override API endpoint URL. Auto-selected from provider if omitted.")
    parser.add_argument("--api-key", default="", help="API key. Auto-read from env var if omitted.")
    parser.add_argument(
        "--families",
        default="",
        help="Comma-separated substrings to filter family directory names (e.g. 'subckt_extract,parameter_edit'). Default: all.",
    )
    parser.add_argument("--max-cases", type=int, default=1_000_000, help="Max cases per family.")
    parser.add_argument("--timeout-s", type=int, default=120, help="Per-request timeout seconds.")
    parser.add_argument("--max-retries", type=int, default=2, help="Retries for transient errors.")
    parser.add_argument("--sleep-s", type=float, default=0.0, help="Sleep between requests (sequential mode only).")
    parser.add_argument("--concurrency", type=int, default=20, help="Number of parallel API calls per family (default: 20).")
    parser.add_argument(
        "--flat-concurrency", type=int, default=0,
        help="If > 0, run all cases across all families in a single ThreadPoolExecutor of this size, "
             "instead of sequential per-family. Eliminates the per-family barrier and lets thinking-ON "
             "edit runs match recognition-runner throughput. Overrides --concurrency when set.",
    )
    parser.add_argument(
        "--shuffle-cases",
        action="store_true",
        help="Shuffle case order for equivalence_judgment families before running.",
    )
    parser.add_argument(
        "--shuffle-seed",
        type=int,
        default=0,
        help="Base random seed used when --shuffle-cases is enabled.",
    )
    parser.add_argument(
        "--skip-done",
        action="store_true",
        help="Skip a family entirely if its output sub-directory already contains any files.",
    )
    parser.add_argument(
        "--keep-hint-comments",
        action="store_true",
        help="Keep whole-line '*' comments in netlists sent to the model.",
    )
    parser.add_argument(
        "--representation",
        choices=["spice", "pyspice"],
        default="spice",
        help="Circuit representation: spice (default) or pyspice.",
    )
    parser.add_argument(
        "--prompt-cache-retention",
        choices=["in_memory", "24h"],
        help="Optional prompt cache retention policy (OpenAI Responses API only).",
    )
    parser.add_argument(
        "--deepseek-thinking",
        choices=["disabled", "enabled"],
        default="enabled",
        help="DeepSeek thinking mode. Only sent for provider=deepseek.",
    )
    parser.add_argument(
        "--thinking",
        choices=["on", "off"],
        default=None,
        help="Cross-provider thinking switch. 'off' injects provider-specific disable flag.",
    )
    args = parser.parse_args(argv)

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
    thinking_mode = args.thinking

    cases_root = Path(args.cases_root)
    out_run_dir = Path(args.out_run_dir)
    out_run_dir.mkdir(parents=True, exist_ok=True)

    family_dirs = _discover_family_dirs(cases_root)
    if not family_dirs:
        raise SystemExit(f"No family case-set directories found under {cases_root}")

    patterns = [p.strip() for p in args.families.split(",") if p.strip()]
    family_dirs = _filter_families(family_dirs, patterns)
    if not family_dirs:
        raise SystemExit(f"No family directories matched the filter: {args.families!r}")

    print(f"Provider: {provider}  Model: {model}  API: {api_url}", file=sys.stderr)
    print(f"Found {len(family_dirs)} family case-set(s) to run:", file=sys.stderr)
    for d in family_dirs:
        n = sum(1 for _ in (d / "cases").rglob("case.json"))
        print(f"  {d.name}  ({n} cases)", file=sys.stderr)
    print(file=sys.stderr)

    strip_hint_comments = not bool(args.keep_hint_comments)
    all_stats: list[dict] = []
    total_ran = 0
    total_skipped = 0
    total_failures = 0

    if args.flat_concurrency > 0:
        # Flat mode: gather ALL non-skipped families, run cases in one big pool.
        family_specs: list[tuple[Path, Path]] = []
        for family_dir in family_dirs:
            out_family_dir = out_run_dir / family_dir.name
            if args.skip_done and out_family_dir.exists() and any(out_family_dir.iterdir()):
                n = sum(1 for f in out_family_dir.iterdir() if f.is_file())
                print(f"[SKIP] {family_dir.name}: {n} output files already exist", file=sys.stderr)
                all_stats.append({"family_dir": family_dir.name, "skipped_family": True, "existing_files": n})
                continue
            family_specs.append((family_dir, out_family_dir))

        if family_specs:
            t0 = time.time()
            flat_stats = _run_flat(
                family_specs,
                provider=provider, model=model, api_url=api_url, api_key=api_key,
                timeout_s=args.timeout_s, max_retries=args.max_retries,
                sleep_s=args.sleep_s, max_cases=args.max_cases,
                strip_hint_comments=strip_hint_comments,
                prompt_cache_retention=args.prompt_cache_retention,
                shuffle_cases=args.shuffle_cases, shuffle_seed=args.shuffle_seed,
                thinking_type=thinking_type, thinking_mode=thinking_mode,
                concurrency=args.flat_concurrency,
                representation=args.representation,
            )
            elapsed = time.time() - t0
            for stats in flat_stats:
                stats["elapsed_s"] = round(elapsed, 1)  # shared total elapsed
                all_stats.append(stats)
                total_ran += stats["ran"]
                total_skipped += stats["skipped_existing"]
                total_failures += stats["failures"]
    else:
        for family_dir in family_dirs:
            out_family_dir = out_run_dir / family_dir.name
            if args.skip_done and out_family_dir.exists() and any(out_family_dir.iterdir()):
                n = sum(1 for f in out_family_dir.iterdir() if f.is_file())
                print(f"[SKIP] {family_dir.name}: {n} output files already exist", file=sys.stderr)
                all_stats.append({"family_dir": family_dir.name, "skipped_family": True, "existing_files": n})
                continue

            print(f"[RUN]  {family_dir.name} ...", file=sys.stderr)
            t0 = time.time()
            stats = _run_family(
                family_dir,
                out_family_dir,
                provider=provider,
                model=model,
                api_url=api_url,
                api_key=api_key,
                timeout_s=args.timeout_s,
                max_retries=args.max_retries,
                sleep_s=args.sleep_s,
                max_cases=args.max_cases,
                strip_hint_comments=strip_hint_comments,
                prompt_cache_retention=args.prompt_cache_retention,
                shuffle_cases=args.shuffle_cases,
                shuffle_seed=args.shuffle_seed,
                thinking_type=thinking_type,
                thinking_mode=thinking_mode,
                concurrency=args.concurrency,
                representation=args.representation,
            )
            elapsed = time.time() - t0
            stats["elapsed_s"] = round(elapsed, 1)
            all_stats.append(stats)
            total_ran += stats["ran"]
            total_skipped += stats["skipped_existing"]
            total_failures += stats["failures"]
            print(
                f"       ran={stats['ran']} skipped={stats['skipped_existing']} "
                f"failures={stats['failures']} elapsed={elapsed:.0f}s",
                file=sys.stderr,
            )

    summary = {
        "cases_root": str(cases_root),
        "out_run_dir": str(out_run_dir),
        "model": model,
        "provider": provider,
        "api_url": api_url,
        "families_processed": len(all_stats),
        "temporarily_disabled_families": sorted(_TEMP_DISABLED_FAMILIES),
        "total_ran": total_ran,
        "total_skipped_existing": total_skipped,
        "total_failures": total_failures,
        "prompt_view": {"strip_leading_star_comment_lines": strip_hint_comments},
        "deepseek_thinking": thinking_type,
        "thinking_mode": thinking_mode,
        "shuffle_cases": bool(args.shuffle_cases),
        "shuffle_scope": "equivalence_judgment_families_only" if args.shuffle_cases else None,
        "shuffle_seed": args.shuffle_seed if args.shuffle_cases else None,
        "family_stats": all_stats,
    }
    summary_path = out_run_dir / "run_summary.json"
    summary_path.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(
        {
            "out_run_dir": str(out_run_dir),
            "families": len(all_stats),
            "total_ran": total_ran,
            "total_failures": total_failures,
        },
        indent=2,
    ))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
