from __future__ import annotations

from pathlib import Path
from typing import Any


_DIFFICULTY_MAP = {
    "L1": "simple",
    "L2": "medium",
    "L3": "complex",
}


def infer_case_bucket(case: dict[str, Any]) -> str:
    case_id = str(case.get("case_id", "")).lower()
    for prefix in ("simple_", "medium_", "complex_"):
        if case_id.startswith(prefix):
            return prefix[:-1]

    bucket = case.get("bucket")
    if isinstance(bucket, str) and bucket:
        return bucket

    meta = case.get("metadata") or {}
    meta_bucket = meta.get("bucket")
    if isinstance(meta_bucket, str) and meta_bucket:
        return meta_bucket

    difficulty = case.get("difficulty") or meta.get("difficulty")
    if isinstance(difficulty, str):
        mapped = _DIFFICULTY_MAP.get(difficulty.upper())
        if mapped:
            return mapped

    return "unknown"


def infer_bucket_from_case_id(case_id: str) -> str:
    low = case_id.lower()
    for b in ("simple", "medium", "complex"):
        if low.startswith(b + "_"):
            return b
    return "unknown"


def make_selected_case_entry(case: dict[str, Any], case_json: Path) -> dict[str, Any]:
    return {
        "case_id": case.get("case_id"),
        "bucket": infer_case_bucket(case),
        "family": case.get("family"),
        "case_json": str(case_json),
    }
