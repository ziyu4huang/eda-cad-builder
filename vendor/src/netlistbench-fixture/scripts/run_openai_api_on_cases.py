#!/usr/bin/env python3

import argparse
import json
import os
import time
from http.client import RemoteDisconnected
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError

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

def strip_leading_star_comment_lines(spice_text: str) -> str:
    """
    SPICE uses '*' as a whole-line comment marker. Many generated cases include
    hinting header comments (e.g. case names, distractor annotations). For some
    runs we want the model to see only the executable netlist content.
    """
    # Preserve line count by blanking comment lines rather than deleting them.
    out_lines: list[str] = []
    for line in spice_text.splitlines():
        if line.lstrip().startswith("*"):
            out_lines.append("")
        else:
            out_lines.append(line)
    return "\n".join(out_lines) + ("\n" if spice_text.endswith("\n") else "")


def load_case(case_json: Path) -> dict[str, Any]:
    return json.loads(case_json.read_text(encoding="utf-8"))


_SYSTEM_SPICE = (
    "Apply the requested edit and output the COMPLETE rewritten netlist.\n"
    "Use valid and conventional SPICE netlist syntax.\n"
    "Preserve every device, comment, and directive from the source unless "
    "the instruction modifies them.\n"
    "Must end with .end. Do NOT return only changed lines or only the new device.\n"
    "No code fences, no explanations.\n"
)

_SYSTEM_PYSPICE = (
    "Apply the requested edit and output the COMPLETE rewritten Python script.\n"
    "Use valid and conventional PYSPICE netlist syntax.\n"
    "Preserve every circuit element, class definition, and subcircuit call from "
    "the source unless the instruction modifies them.\n"
    "Output must be valid Python. Do NOT return only changed lines.\n"
    "No code fences, no explanations.\n"
)


def build_prompt(
    case: dict[str, Any],
    source_text: str,
    *,
    strip_hint_comments: bool,
    representation: str = "spice",
) -> tuple[str, str]:
    instruction = case["edit_intent"]["instruction"]
    system_instructions = _SYSTEM_PYSPICE if representation == "pyspice" else _SYSTEM_SPICE
    if strip_hint_comments and representation == "spice":
        source_text = strip_leading_star_comment_lines(source_text)
    source_label = "Source script" if representation == "pyspice" else "Source netlist"
    user_input = f"{source_label}:\n{source_text}\nInstruction:\n{instruction}\n"
    return system_instructions, user_input


def main() -> int:
    parser = argparse.ArgumentParser(description="Run OpenAI API on a set of benchmark cases and write raw model outputs.")
    parser.add_argument("--case-root", required=True, help="Directory containing case subdirectories (each with case.json/source.sp).")
    parser.add_argument("--out-run-dir", required=True, help="Directory to write model outputs (one <case_id>.sp per case).")
    parser.add_argument("--max-cases", type=int, default=20, help="Maximum number of cases to run.")
    parser.add_argument("--model", default=os.environ.get("OPENAI_MODEL", ""), help="Model ID (default: $OPENAI_MODEL).")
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
    parser.add_argument("--timeout-s", type=int, default=120, help="Per-request timeout in seconds.")
    parser.add_argument("--max-retries", type=int, default=1, help="Retries for transient network/5xx/429 errors.")
    parser.add_argument("--sleep-s", type=float, default=0.0, help="Optional sleep between requests.")
    parser.add_argument(
        "--deepseek-thinking",
        choices=["disabled", "enabled"],
        default="enabled",
        help="DeepSeek thinking mode. Only sent for provider=deepseek.",
    )
    parser.add_argument(
        "--keep-hint-comments",
        action="store_true",
        help="Keep whole-line '*' comments in netlists when sending them to the model (default strips hinting headers).",
    )
    parser.add_argument(
        "--representation",
        choices=["spice", "pyspice"],
        default="spice",
        help="Circuit representation: spice (default) or pyspice. Controls prompt and output file extension.",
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

    case_root = Path(args.case_root)
    out_run_dir = Path(args.out_run_dir)
    out_run_dir.mkdir(parents=True, exist_ok=True)

    case_paths = sorted(case_root.glob("*/case.json"))
    if not case_paths:
        raise SystemExit(f"No case.json found under {case_root}")

    ran = 0
    failures: list[dict[str, Any]] = []
    selected_cases: list[dict[str, Any]] = []
    selected_bucket_counts: dict[str, int] = {}
    for case_json in case_paths:
        if ran >= args.max_cases:
            break
        case = load_case(case_json)
        case_id = case["case_id"]
        entry = make_selected_case_entry(case, case_json)
        selected_cases.append(entry)
        bucket = str(entry["bucket"])
        selected_bucket_counts[bucket] = selected_bucket_counts.get(bucket, 0) + 1
        source_path = Path(case["source_artifact"]["path"])
        source_text = source_path.read_text(encoding="utf-8")
        strip_hint_comments = not bool(args.keep_hint_comments)
        system_instructions, user_input = build_prompt(
            case, source_text,
            strip_hint_comments=strip_hint_comments,
            representation=args.representation,
        )

        out_ext = ".py" if args.representation == "pyspice" else ".sp"
        out_path = out_run_dir / f"{case_id}{out_ext}"
        if out_path.exists():
            ran += 1
            continue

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
                thinking_type=thinking_type,
            )
        except HTTPError as exc:
            body = exc.read().decode("utf-8", errors="replace") if exc.fp else str(exc)
            failures.append({"case_id": case_id, "error": f"HTTPError {exc.code}", "details": body})
            ran += 1
            continue
        except (URLError, TimeoutError, RemoteDisconnected) as exc:
            failures.append({"case_id": case_id, "error": "NetworkError", "details": str(exc)})
            ran += 1
            continue

        if not output_text:
            failures.append({"case_id": case_id, "error": "EmptyOutput", "details": {}})
            ran += 1
            continue

        out_path.write_text(output_text + ("\n" if not output_text.endswith("\n") else ""), encoding="utf-8")
        ran += 1
        if args.sleep_s:
            time.sleep(args.sleep_s)

    (out_run_dir / "metadata.json").write_text(
        json.dumps(
            {
                "case_root": str(case_root),
                "model": model,
                "provider": provider,
                "api_url": api_url,
                "max_cases": args.max_cases,
                "max_retries": args.max_retries,
                "deepseek_thinking": thinking_type,
                "representation": args.representation,
                "prompt_view": {
                    "strip_leading_star_comment_lines": strip_hint_comments,
                },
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
