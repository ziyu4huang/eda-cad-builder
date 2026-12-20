#!/usr/bin/env python3
"""Phase 4 — runner for recognition cases.

Sends each case prompt to a model and stores the raw response under:
  <out-run-dir>/<representation>/<case_id>.txt

Per spec §4: the system prompt enforces strict-JSON output; the user prompt
is the per-case `instruction` plus the source rendered in the requested
representation.

Usage:
  run_recognition_on_cases.py \\
      --cases-root benchmark/Cases/v5_clean_recognition \\
      --representation {spice,pyspice,ir} \\
      --model deepseek-chat --out-run-dir benchmark/runs/<slug>

Concurrency: default 20 (per plan §Phase 4). HTTP-only retries.
"""
from __future__ import annotations

import argparse
import concurrent.futures as futures
import json
import os
import sys
import time
from http.client import RemoteDisconnected
from pathlib import Path
from urllib.error import HTTPError, URLError

sys.path.insert(0, str(Path(__file__).resolve().parent))
from api_client import (  # noqa: E402
    call_api_with_retries,
    get_api_key_from_env,
    get_default_api_url,
    infer_provider,
)

REPO = Path(__file__).resolve().parents[1]

SYSTEM_PROMPT = (
    "You read circuit netlists and answer structured-recognition questions.\n"
    "Return only a single JSON object. Do not include any prose, explanations, "
    "or markdown code fences in your response."
)

REPR_FILES = {"spice": "spice.sp", "pyspice": "pyspice.py", "ir": "ir.json"}
REPR_FENCES = {"spice": "spice", "pyspice": "python", "ir": "json"}


def discover_cases(cases_root: Path) -> list[Path]:
    """Return list of case directories (each containing case.json)."""
    return sorted(p.parent for p in cases_root.rglob("case.json"))


def render_user_prompt(case_dir: Path, case: dict, representation: str) -> str:
    src_file = case_dir / REPR_FILES[representation]
    if not src_file.exists():
        raise FileNotFoundError(f"{src_file} missing for case {case['case_id']}")
    fence_lang = REPR_FENCES[representation]
    netlist = src_file.read_text(encoding="utf-8")
    return (
        f"Netlist:\n```{fence_lang}\n{netlist.rstrip()}\n```\n\n"
        f"Question:\n{case['instruction']}\n"
    )


def run_one(
    case_dir: Path,
    representation: str,
    *,
    provider: str,
    api_url: str,
    api_key: str,
    model: str,
    timeout_s: int,
    max_retries: int,
    thinking_type: str | None,
    thinking_mode: str | None,
    out_dir: Path,
) -> dict:
    case = json.loads((case_dir / "case.json").read_text())
    case_id = case["case_id"]
    out_path = out_dir / f"{case_id}.txt"
    if out_path.exists():
        return {"case_id": case_id, "status": "cached"}

    user_prompt = render_user_prompt(case_dir, case, representation)
    try:
        text = call_api_with_retries(
            provider,
            api_url=api_url,
            api_key=api_key,
            model=model,
            system=SYSTEM_PROMPT,
            user=user_prompt,
            timeout_s=timeout_s,
            max_retries=max_retries,
            thinking_type=thinking_type,
            thinking_mode=thinking_mode,
        )
    except HTTPError as exc:
        body = exc.read().decode("utf-8", errors="replace") if exc.fp else str(exc)
        return {"case_id": case_id, "status": "http_error", "code": exc.code, "details": body[:500]}
    except (URLError, TimeoutError, RemoteDisconnected) as exc:
        return {"case_id": case_id, "status": "network_error", "details": str(exc)}

    out_path.write_text((text or "") + ("\n" if text and not text.endswith("\n") else ""), encoding="utf-8")
    return {"case_id": case_id, "status": "ok", "bytes": len(text or "")}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--cases-root", required=True,
                    help="Root containing case subdirs (e.g. benchmark/Cases/v5_clean_recognition).")
    ap.add_argument("--representation", required=True, choices=list(REPR_FILES.keys()))
    ap.add_argument("--out-run-dir", required=True,
                    help="Per-rep output dir; each case writes <case_id>.txt here.")
    ap.add_argument("--model", default=os.environ.get("OPENAI_MODEL", ""))
    ap.add_argument("--provider", default="")
    ap.add_argument("--api-url", default="")
    ap.add_argument("--api-key", default="")
    ap.add_argument("--timeout-s", type=int, default=60)
    ap.add_argument("--max-retries", type=int, default=2)
    ap.add_argument("--concurrency", type=int, default=20)
    ap.add_argument("--max-cases", type=int, default=None,
                    help="Limit for smoke tests / pilots.")
    ap.add_argument("--deepseek-thinking", choices=["disabled", "enabled"], default="enabled")
    ap.add_argument("--thinking", choices=["on", "off"], default=None,
                    help="Cross-provider thinking switch. 'off' injects provider-specific disable.")
    args = ap.parse_args()

    model = args.model.strip()
    if not model:
        raise SystemExit("--model required (or set OPENAI_MODEL)")
    provider = args.provider.strip() or infer_provider(model)
    api_key = args.api_key.strip() or get_api_key_from_env(provider)
    if not api_key:
        raise SystemExit(f"API key missing for provider={provider}")
    api_url = args.api_url.strip() or get_default_api_url(provider)
    thinking_type = args.deepseek_thinking if provider == "deepseek" else None
    thinking_mode = args.thinking

    cases_root = (REPO / args.cases_root) if not Path(args.cases_root).is_absolute() else Path(args.cases_root)
    out_dir = (REPO / args.out_run_dir) if not Path(args.out_run_dir).is_absolute() else Path(args.out_run_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    case_dirs = discover_cases(cases_root)
    if args.max_cases is not None:
        case_dirs = case_dirs[: args.max_cases]
    if not case_dirs:
        raise SystemExit(f"No cases under {cases_root}")

    print(f"[runner] {len(case_dirs)} cases × rep={args.representation} → {out_dir}", flush=True)
    results: list[dict] = []
    t0 = time.time()
    with futures.ThreadPoolExecutor(max_workers=args.concurrency) as pool:
        future_map = {
            pool.submit(
                run_one,
                case_dir,
                args.representation,
                provider=provider,
                api_url=api_url,
                api_key=api_key,
                model=model,
                timeout_s=args.timeout_s,
                max_retries=args.max_retries,
                thinking_type=thinking_type,
                thinking_mode=thinking_mode,
                out_dir=out_dir,
            ): case_dir
            for case_dir in case_dirs
        }
        done = 0
        for fut in futures.as_completed(future_map):
            r = fut.result()
            results.append(r)
            done += 1
            if done % 25 == 0 or done == len(case_dirs):
                print(f"  [{done}/{len(case_dirs)}] last={r['status']}", flush=True)

    dt = time.time() - t0
    summary = {
        "cases_root": str(cases_root.relative_to(REPO)) if cases_root.is_relative_to(REPO) else str(cases_root),
        "representation": args.representation,
        "model": model,
        "provider": provider,
        "api_url": api_url,
        "n_cases": len(case_dirs),
        "concurrency": args.concurrency,
        "elapsed_s": round(dt, 2),
        "status_counts": {s: sum(1 for r in results if r["status"] == s) for s in {r["status"] for r in results}},
        "errors": [r for r in results if r["status"] not in ("ok", "cached")][:20],
    }
    (out_dir / "metadata.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
