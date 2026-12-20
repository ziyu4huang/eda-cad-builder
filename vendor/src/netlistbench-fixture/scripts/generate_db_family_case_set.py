#!/usr/bin/env python3

from __future__ import annotations

import argparse
import json
import math
import random
from pathlib import Path

try:
    from generate_equivalence_judgment_cases import generate as generate_equivalence_judgment
    from generate_equivalence_negative_cases import generate as generate_equivalence_judgment_negative
    from generate_basic_compound_edit_sequence_cases import generate as generate_basic_compound_edit_sequence
    from generate_basic_compound_edit_sequence_cases import SUBCKT_INTERNAL_DEFAULT_STEP_LIBRARY
    from generate_connectivity_edit_cases import collect_candidates as collect_connectivity_candidates
    from generate_connectivity_edit_cases import generate as generate_connectivity_edit
    from generate_device_add_cases import collect_nodes, generate as generate_device_add
    from generate_device_remove_cases import find_removable, generate as generate_device_remove
    from generate_device_replace_cases import find_replaceable, generate as generate_device_replace
    from generate_parameter_edit_cases import find_candidates, generate as generate_parameter_edit
    from generate_rename_propagation_cases import collect_node_usage as collect_rename_node_usage
    from generate_rename_propagation_cases import EXCLUDED_NODES as RENAME_EXCLUDED_NODES
    from generate_rename_propagation_cases import generate as generate_rename_propagation
    from generate_subckt_inline_expand_cases import parse_subckt_candidates as parse_inline_expand_candidates
    from generate_subckt_inline_expand_cases import generate as generate_subckt_inline_expand
    from generate_subckt_port_swap_cases import find_subckt_candidates as find_subckt_port_swap_candidates
    from generate_subckt_port_swap_cases import generate as generate_subckt_port_swap
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_equivalence_judgment_cases import generate as generate_equivalence_judgment
    from scripts.generate_equivalence_negative_cases import generate as generate_equivalence_judgment_negative
    from scripts.generate_basic_compound_edit_sequence_cases import generate as generate_basic_compound_edit_sequence
    from scripts.generate_basic_compound_edit_sequence_cases import SUBCKT_INTERNAL_DEFAULT_STEP_LIBRARY
    from scripts.generate_connectivity_edit_cases import collect_candidates as collect_connectivity_candidates
    from scripts.generate_connectivity_edit_cases import generate as generate_connectivity_edit
    from scripts.generate_device_add_cases import collect_nodes, generate as generate_device_add
    from scripts.generate_device_remove_cases import find_removable, generate as generate_device_remove
    from scripts.generate_device_replace_cases import find_replaceable, generate as generate_device_replace
    from scripts.generate_parameter_edit_cases import find_candidates, generate as generate_parameter_edit
    from scripts.generate_rename_propagation_cases import collect_node_usage as collect_rename_node_usage
    from scripts.generate_rename_propagation_cases import EXCLUDED_NODES as RENAME_EXCLUDED_NODES
    from scripts.generate_rename_propagation_cases import generate as generate_rename_propagation
    from scripts.generate_subckt_inline_expand_cases import parse_subckt_candidates as parse_inline_expand_candidates
    from scripts.generate_subckt_inline_expand_cases import generate as generate_subckt_inline_expand
    from scripts.generate_subckt_port_swap_cases import find_subckt_candidates as find_subckt_port_swap_candidates
    from scripts.generate_subckt_port_swap_cases import generate as generate_subckt_port_swap


import os as _os
_CORPUS_ROOT = _os.environ.get("NETBENCH_CORPUS_ROOT", "corpus/db")
DEFAULT_BUCKET_DIRS = {
    "simple": Path(f"{_CORPUS_ROOT}/simple"),
    "medium": Path(f"{_CORPUS_ROOT}/medium"),
    "complex": Path(f"{_CORPUS_ROOT}/complex"),
}

DEFAULT_BUCKET_COUNTS = {
    "simple": 34,
    "medium": 33,
    "complex": 33,
}


def _parse_counts(raw: str) -> dict[str, int]:
    out: dict[str, int] = {}
    for item in raw.split(","):
        item = item.strip()
        if not item:
            continue
        if "=" not in item:
            raise ValueError(f"Invalid bucket count item: {item}")
        key, value = item.split("=", 1)
        out[key.strip()] = int(value.strip())
    return out

def _parse_bucket_dirs(raw: str) -> dict[str, Path]:
    out: dict[str, Path] = {}
    for item in raw.split(","):
        item = item.strip()
        if not item:
            continue
        if "=" not in item:
            raise ValueError(f"Invalid bucket dir item: {item}")
        key, value = item.split("=", 1)
        out[key.strip()] = Path(value.strip())
    return out


def _read_lines(path: Path) -> list[str]:
    return path.read_text(encoding="utf-8").splitlines()

def _has_subckt_structure(lines: list[str]) -> bool:
    for line in lines:
        s = line.strip()
        if not s or s.startswith("*"):
            continue
        sl = s.lower()
        if sl.startswith(".subckt"):
            return True
        # Any X* instance implies hierarchical structure (may reference a subckt
        # defined elsewhere); keep edit families that don't operate on subckts
        # on flat sources only.
        if sl.startswith("x"):
            return True
    return False


def _is_parameter_edit_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if _has_subckt_structure(lines):
        return False
    return bool(find_candidates(lines))

def _is_device_add_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if _has_subckt_structure(lines):
        return False
    try:
        return bool(collect_nodes(lines))
    except Exception:
        return False


def _is_device_remove_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if _has_subckt_structure(lines):
        return False
    try:
        return bool(find_removable(lines))
    except Exception:
        return False


def _is_device_replace_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if _has_subckt_structure(lines):
        return False
    try:
        return bool(find_replaceable(lines))
    except Exception:
        return False


def _is_connectivity_edit_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if _has_subckt_structure(lines):
        return False
    try:
        return bool(collect_connectivity_candidates(lines))
    except Exception:
        return False


def _is_rename_propagation_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if _has_subckt_structure(lines):
        return False
    try:
        usage = collect_rename_node_usage(lines)
        candidates = [
            node
            for node, refs in usage.items()
            if node.lower() not in RENAME_EXCLUDED_NODES and len(refs) >= 2
        ]
        return bool(candidates)
    except Exception:
        return False


def _count_device_statements(lines: list[str]) -> int:
    n = 0
    for line in lines:
        s = line.strip()
        if not s or s.startswith("*") or s.startswith("."):
            continue
        if s[0].upper() in {"M", "R", "C", "L", "V", "I", "D"}:
            n += 1
    return n


def _is_basic_compound_edit_sequence_eligible(path: Path) -> bool:
    # For DB sampling, keep compound-edit on flat sources (no subckt) to avoid
    # hierarchical scope ambiguity in basic edit-only evaluation.
    lines = _read_lines(path)
    if _has_subckt_structure(lines):
        return False
    # Heuristic: require multiple distinct basic-edit operations to be possible.
    possible = 0
    if find_candidates(lines):
        possible += 1
    if _is_device_add_eligible(path):
        possible += 1
    if _is_device_remove_eligible(path):
        possible += 1
    if _is_connectivity_edit_eligible(path):
        possible += 1
    if _is_device_replace_eligible(path):
        possible += 1
    if _is_rename_propagation_eligible(path):
        possible += 1
    return possible >= 3 and _count_device_statements(lines) >= 4


def _is_subckt_inline_expand_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not _has_subckt_structure(lines):
        return False
    try:
        return bool(parse_inline_expand_candidates(lines))
    except Exception:
        return False


def _is_subckt_extract_eligible(path: Path) -> bool:
    # Current extract generator derives a flat source by first inline-expanding a
    # hierarchical seed. So sources must be hierarchical and must have a usable
    # inline-expand candidate.
    return _is_subckt_inline_expand_eligible(path)

def _is_subckt_port_swap_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not _has_subckt_structure(lines):
        return False
    try:
        candidates = find_subckt_port_swap_candidates(lines)
        return any(len(c.get("ports", [])) >= 2 for c in candidates)
    except Exception:
        return False


def _is_subckt_port_rename_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not _has_subckt_structure(lines):
        return False
    try:
        return bool(find_subckt_port_rename_candidates(lines))
    except Exception:
        return False


def _is_subckt_port_add_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not _has_subckt_structure(lines):
        return False
    try:
        return bool(find_subckt_port_add_candidates(lines))
    except Exception:
        return False


def _is_subckt_port_delete_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not _has_subckt_structure(lines):
        return False
    try:
        return bool(find_subckt_port_delete_candidates(lines))
    except Exception:
        return False


def _is_subckt_port_promote_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not _has_subckt_structure(lines):
        return False
    try:
        return bool(find_subckt_port_promote_candidates(lines))
    except Exception:
        return False


def _is_subckt_internal_node_rename_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not _has_subckt_structure(lines):
        return False
    try:
        return bool(find_subckt_internal_node_rename_candidates(lines))
    except Exception:
        return False


def _is_equivalence_eligible(path: Path) -> bool:
    lines = _read_lines(path)
    if not any(line.strip() and not line.strip().startswith("*") for line in lines):
        return False
    return not _has_subckt_structure(lines)


def _is_subckt_internal_compound_eligible(path: Path) -> bool:
    # Reuse inline_expand eligibility: needs a subckt with internal devices.
    return _is_subckt_inline_expand_eligible(path)


def _is_subckt_interface_compound_eligible(path: Path) -> bool:
    # Needs subckt with at least one port and at least one instance call.
    return _is_subckt_port_add_eligible(path)


ELIGIBILITY_BY_FAMILY = {
    "parameter_edit": _is_parameter_edit_eligible,
    "device_add": _is_device_add_eligible,
    "device_remove": _is_device_remove_eligible,
    "device_replace": _is_device_replace_eligible,
    "connectivity_edit": _is_connectivity_edit_eligible,
    "rename_propagation": _is_rename_propagation_eligible,
    "basic_compound_edit_sequence": _is_basic_compound_edit_sequence_eligible,
    "subckt_inline_expand": _is_subckt_inline_expand_eligible,
    "subckt_port_swap": _is_subckt_port_swap_eligible,
    "equivalence_judgment": _is_equivalence_eligible,
    "subckt_internal_compound": _is_subckt_internal_compound_eligible,
}

def _count_blocks_in_file(path: Path) -> int:
    n = 0
    in_block = False
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        if raw_line.strip():
            if not in_block:
                n += 1
                in_block = True
        else:
            in_block = False
    return n


def _generate_basic_compound_edit_sequence_db(
    input_path: Path,
    output_root: Path,
    seed: int,
    *,
    num_steps: int,
) -> list[Path]:
    # Default to a flat-only step library for DB sampling.
    step_library = [
        "parameter_edit",
        "device_add",
        "device_remove",
        "connectivity_edit",
        "device_replace",
        "rename_propagation",
    ]
    count = _count_blocks_in_file(input_path)
    return generate_basic_compound_edit_sequence(
        input_path,
        output_root,
        seed,
        count=count,
        num_steps=num_steps,
        step_library=step_library,
    )


def _generate_subckt_internal_compound_db(
    input_path: Path,
    output_root: Path,
    seed: int,
    *,
    num_steps: int,
) -> list[Path]:
    count = _count_blocks_in_file(input_path)
    return generate_basic_compound_edit_sequence(
        input_path,
        output_root,
        seed,
        count=count,
        num_steps=num_steps,
        scope_mode="subckt_internal",
        step_library=list(SUBCKT_INTERNAL_DEFAULT_STEP_LIBRARY),
    )


def _generate_subckt_interface_compound_db(
    input_path: Path,
    output_root: Path,
    seed: int,
    *,
    num_steps: int,
) -> list[Path]:
    count = _count_blocks_in_file(input_path)
    return generate_compound_subckt_interface_edit_sequence(
        input_path,
        output_root,
        seed,
        count=count,
        num_steps=num_steps,
    )


def _generate_subckt_extract_nohint_db(
    input_path: Path,
    output_root: Path,
    seed: int,
) -> list[Path]:
    # Default extract mode in DB flow: no port hints.
    return generate_subckt_extract(input_path, output_root, seed, omit_port_hints=True)

def _assemble_mixed_equivalence_sources(
    *,
    output_root: Path,
    bucket_counts: dict[str, int],
    max_reuse_per_source: int,
    seed: int,
    negative_fraction: float,
) -> tuple[Path, Path, dict]:
    rng = random.Random(seed)
    output_root.mkdir(parents=True, exist_ok=True)

    blocks_pos: list[list[str]] = []
    blocks_neg: list[list[str]] = []
    manifest_entries: list[dict] = []
    source_use_counts: dict[str, int] = {}

    pos_index = 1
    neg_index = 1
    for bucket, count in bucket_counts.items():
        bucket_dir = DEFAULT_BUCKET_DIRS[bucket]
        eligible = _eligible_files(bucket_dir, "equivalence_judgment")
        actual_count = min(count, len(eligible) * max_reuse_per_source)
        assignments = _assign_source_uses(eligible, actual_count, max_reuse_per_source, rng)

        neg_count = int(round(actual_count * negative_fraction))
        neg_count = max(0, min(actual_count, neg_count))
        pos_count = actual_count - neg_count

        rng.shuffle(assignments)
        labels = (["pos"] * pos_count) + (["neg"] * neg_count)
        rng.shuffle(labels)

        bucket_use_index: dict[str, int] = {}
        for source_path, label in zip(assignments, labels, strict=True):
            source_key = source_path.as_posix()
            source_use_counts[source_key] = source_use_counts.get(source_key, 0) + 1
            bucket_use_index[source_key] = bucket_use_index.get(source_key, 0) + 1

            if label == "pos":
                case_id = f"{bucket}_equivalence_pos_{pos_index:03d}"
                blocks_pos.append(_build_block(case_id, source_path))
                pos_index += 1
                family = "equivalence_judgment"
                expected_answer = "yes"
            else:
                case_id = f"{bucket}_equivalence_neg_{neg_index:03d}"
                blocks_neg.append(_build_block(case_id, source_path))
                neg_index += 1
                family = "equivalence_judgment_negative"
                expected_answer = "no"

            manifest_entries.append(
                {
                    "case_id": case_id,
                    "family": family,
                    "bucket": bucket,
                    "label": expected_answer,
                    "source_path": source_key,
                    "source_use_index": bucket_use_index[source_key],
                    "global_source_use_count": source_use_counts[source_key],
                }
            )

    pos_source_file = output_root / "assembled_sources_equiv_pos.sp"
    neg_source_file = output_root / "assembled_sources_equiv_neg.sp"
    pos_source_file.write_text("\n\n".join("\n".join(block) for block in blocks_pos) + ("\n" if blocks_pos else ""), encoding="utf-8")
    neg_source_file.write_text("\n\n".join("\n".join(block) for block in blocks_neg) + ("\n" if blocks_neg else ""), encoding="utf-8")

    manifest = {
        "family": "equivalence_judgment",
        "seed": seed,
        "max_reuse_per_source": max_reuse_per_source,
        "bucket_counts": bucket_counts,
        "negative_fraction": negative_fraction,
        "total_cases": len(manifest_entries),
        "unique_sources": len(source_use_counts),
        "max_observed_source_reuse": max(source_use_counts.values(), default=0),
        "source_use_counts": dict(sorted(source_use_counts.items())),
        "entries": manifest_entries,
    }
    (output_root / "source_selection_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return pos_source_file, neg_source_file, manifest


def _generate_equivalence_judgment_mixed_db(
    input_path: Path,
    output_root: Path,
    seed: int,
    *,
    bucket_counts: dict[str, int],
    max_reuse_per_source: int,
    negative_fraction: float,
) -> list[Path]:
    # Assemble two source files so we can call the existing positive/negative generators
    # while keeping case_ids disjoint in a single output_root/cases directory.
    pos_source, neg_source, _manifest = _assemble_mixed_equivalence_sources(
        output_root=output_root,
        bucket_counts=bucket_counts,
        max_reuse_per_source=max_reuse_per_source,
        seed=seed,
        negative_fraction=negative_fraction,
    )
    case_root = output_root / "cases"
    created: list[Path] = []
    if pos_source.exists() and pos_source.read_text(encoding="utf-8").strip():
        created.extend(generate_equivalence_judgment(pos_source, case_root, seed))
    if neg_source.exists() and neg_source.read_text(encoding="utf-8").strip():
        created.extend(generate_equivalence_judgment_negative(neg_source, case_root, seed))
    return created


GENERATOR_BY_FAMILY = {
    "parameter_edit": generate_parameter_edit,
    "device_add": generate_device_add,
    "device_remove": generate_device_remove,
    "device_replace": generate_device_replace,
    "connectivity_edit": generate_connectivity_edit,
    "rename_propagation": generate_rename_propagation,
    "basic_compound_edit_sequence": _generate_basic_compound_edit_sequence_db,
    "subckt_inline_expand": generate_subckt_inline_expand,
    "subckt_port_swap": generate_subckt_port_swap,
    "equivalence_judgment": generate_equivalence_judgment,
    "subckt_internal_compound": _generate_subckt_internal_compound_db,
}

# Families that require a --num-steps argument (dispatched via special-case in main()).
_COMPOUND_FAMILIES = {
    "basic_compound_edit_sequence",
    "subckt_internal_compound",
    "subckt_interface_compound",
}


def _body_lines(path: Path) -> list[str]:
    lines = _read_lines(path)
    if lines and lines[0].strip().startswith("*"):
        lines = lines[1:]
    return [line for line in lines if line.strip()]


def _eligible_files(bucket_dir: Path, family: str) -> list[Path]:
    predicate = ELIGIBILITY_BY_FAMILY[family]
    files = sorted(path for path in bucket_dir.glob("*.sp") if path.is_file())
    return [path for path in files if predicate(path)]


def _assign_source_uses(paths: list[Path], count: int, max_reuse: int, rng: random.Random) -> list[Path]:
    if count <= 0:
        return []
    needed_unique = math.ceil(count / max_reuse)
    if len(paths) < needed_unique:
        raise ValueError(f"Need at least {needed_unique} eligible sources, found {len(paths)}")

    chosen = rng.sample(paths, needed_unique)
    rng.shuffle(chosen)

    assignments: list[Path] = []
    remaining = count
    while remaining > 0:
        progressed = False
        for path in chosen:
            if remaining <= 0:
                break
            current_uses = assignments.count(path)
            if current_uses >= max_reuse:
                continue
            assignments.append(path)
            remaining -= 1
            progressed = True
        if not progressed:
            raise ValueError("Could not satisfy reuse cap while assigning sources")
    rng.shuffle(assignments)
    return assignments


def _build_block(case_id: str, source_path: Path) -> list[str]:
    block = [f"* {case_id}", f"* source_path={source_path.as_posix()}"]
    block.extend(_body_lines(source_path))
    return block


def assemble_source_file(
    family: str,
    output_root: Path,
    bucket_dirs: dict[str, Path],
    bucket_counts: dict[str, int],
    max_reuse_per_source: int,
    seed: int,
) -> tuple[Path, dict]:
    rng = random.Random(seed)
    output_root.mkdir(parents=True, exist_ok=True)

    blocks: list[list[str]] = []
    manifest_entries: list[dict] = []
    source_use_counts: dict[str, int] = {}

    running_index = 1
    for bucket, count in bucket_counts.items():
        bucket_dir = bucket_dirs[bucket]
        eligible = _eligible_files(bucket_dir, family)
        assignments = _assign_source_uses(eligible, count, max_reuse_per_source, rng)

        bucket_use_index: dict[str, int] = {}
        for source_path in assignments:
            source_key = source_path.as_posix()
            source_use_counts[source_key] = source_use_counts.get(source_key, 0) + 1
            bucket_use_index[source_key] = bucket_use_index.get(source_key, 0) + 1
            case_id = f"{bucket}_{family}_{running_index:03d}"
            blocks.append(_build_block(case_id, source_path))
            manifest_entries.append(
                {
                    "case_id": case_id,
                    "family": family,
                    "bucket": bucket,
                    "source_path": source_key,
                    "source_use_index": bucket_use_index[source_key],
                    "global_source_use_count": source_use_counts[source_key],
                }
            )
            running_index += 1

    source_file = output_root / "assembled_sources.sp"
    source_text = "\n\n".join("\n".join(block) for block in blocks) + "\n"
    source_file.write_text(source_text, encoding="utf-8")

    manifest = {
        "family": family,
        "seed": seed,
        "max_reuse_per_source": max_reuse_per_source,
        "bucket_counts": bucket_counts,
        "total_cases": len(manifest_entries),
        "unique_sources": len(source_use_counts),
        "max_observed_source_reuse": max(source_use_counts.values(), default=0),
        "source_use_counts": dict(sorted(source_use_counts.items())),
        "entries": manifest_entries,
    }
    manifest_path = output_root / "source_selection_manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return source_file, manifest


def main() -> int:
    parser = argparse.ArgumentParser(description="Assemble and generate a family case set from corpus/db with capped source reuse.")
    parser.add_argument("--family", choices=sorted(GENERATOR_BY_FAMILY), required=True)
    parser.add_argument(
        "--bucket-counts",
        default="simple=34,medium=33,complex=33",
        help="Comma-separated per-bucket target counts, e.g. simple=34,medium=33,complex=33",
    )
    parser.add_argument(
        "--bucket-dirs",
        default="",
        help="Optional override for source pool directories, e.g. simple=corpus/db/simple,medium=corpus/db/medium,complex=corpus/db/complex",
    )
    parser.add_argument(
        "--max-reuse-per-source",
        type=int,
        default=None,
        help=(
            "Per-family reuse cap. Default: 3 for normal families; "
            "1 for equivalence_judgment."
        ),
    )
    parser.add_argument("--seed", type=int, default=0)
    parser.add_argument("--output-root", type=Path, required=True)
    parser.add_argument(
        "--equiv-negative-fraction",
        type=float,
        default=0.5,
        help="For equivalence_judgment: fraction of negative (expected_answer=no) cases per bucket.",
    )
    parser.add_argument(
        "--compound-num-steps",
        type=int,
        default=3,
        help="For basic_compound_edit_sequence only: number of ordered edit steps per case (e.g. 3 or 6).",
    )
    args = parser.parse_args()

    bucket_counts = _parse_counts(args.bucket_counts)
    bucket_dirs = dict(DEFAULT_BUCKET_DIRS)
    if args.bucket_dirs.strip():
        bucket_dirs.update(_parse_bucket_dirs(args.bucket_dirs))
    missing = sorted(set(bucket_counts) - set(bucket_dirs))
    if missing:
        raise ValueError(f"bucket_counts contains buckets with no directory mapping: {missing}")

    default_max_reuse = 1 if args.family == "equivalence_judgment" else 3
    effective_max_reuse = args.max_reuse_per_source if args.max_reuse_per_source is not None else default_max_reuse

    if args.family == "equivalence_judgment":
        if not (0.0 <= args.equiv_negative_fraction <= 1.0):
            raise ValueError("--equiv-negative-fraction must be between 0 and 1")
        created = _generate_equivalence_judgment_mixed_db(
            Path(""),
            args.output_root,
            args.seed,
            bucket_counts=bucket_counts,
            max_reuse_per_source=effective_max_reuse,
            negative_fraction=args.equiv_negative_fraction,
        )
        manifest = json.loads((args.output_root / "source_selection_manifest.json").read_text(encoding="utf-8"))
        summary = {
            "family": args.family,
            "seed": args.seed,
            "manifest": str(args.output_root / "source_selection_manifest.json"),
            "case_root": str(args.output_root / "cases"),
            "generated_case_count": len(created),
            "unique_sources": manifest["unique_sources"],
            "max_observed_source_reuse": manifest["max_observed_source_reuse"],
            "negative_fraction": args.equiv_negative_fraction,
            "max_reuse_per_source": effective_max_reuse,
            "assembled_sources_pos": str(args.output_root / "assembled_sources_equiv_pos.sp"),
            "assembled_sources_neg": str(args.output_root / "assembled_sources_equiv_neg.sp"),
        }
        print(json.dumps(summary, indent=2))
        return 0

    source_file, manifest = assemble_source_file(
        args.family,
        args.output_root,
        bucket_dirs,
        bucket_counts,
        effective_max_reuse,
        args.seed,
    )

    case_root = args.output_root / "cases"
    if args.family in _COMPOUND_FAMILIES:
        created = GENERATOR_BY_FAMILY[args.family](source_file, case_root, args.seed, num_steps=args.compound_num_steps)
    else:
        created = GENERATOR_BY_FAMILY[args.family](source_file, case_root, args.seed)
    summary = {
        "family": args.family,
        "seed": args.seed,
        "source_file": str(source_file),
        "manifest": str(args.output_root / "source_selection_manifest.json"),
        "case_root": str(case_root),
        "generated_case_count": len(created),
        "unique_sources": manifest["unique_sources"],
        "max_observed_source_reuse": manifest["max_observed_source_reuse"],
    }
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
