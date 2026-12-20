#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path

try:
    from generate_equivalence_judgment_cases import (
        NODE_INDEX_BY_PREFIX,
        PROMPT_TEMPLATES,
        SUPPORTED_PREFIXES,
        _ir_compare_diagnostics,
        apply_inverse_rename,
        parse_case_id,
        split_blocks,
        transform_equivalent_netlist,
        validate_positive_pair,
        write_text,
    )
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_equivalence_judgment_cases import (
        NODE_INDEX_BY_PREFIX,
        PROMPT_TEMPLATES,
        SUPPORTED_PREFIXES,
        _ir_compare_diagnostics,
        apply_inverse_rename,
        parse_case_id,
        split_blocks,
        transform_equivalent_netlist,
        validate_positive_pair,
        write_text,
    )


NEGATIVE_STRATEGIES = [
    "change_connection",
    "change_scalar_value",
]


def candidate_connection_edits(lines: list[str]) -> list[dict]:
    candidates: list[dict] = []
    existing_nodes = set()
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix not in SUPPORTED_PREFIXES:
            continue
        for token_index in NODE_INDEX_BY_PREFIX[prefix]:
            if token_index < len(tokens):
                existing_nodes.add(tokens[token_index])
    for line_index, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix not in SUPPORTED_PREFIXES:
            continue
        for token_index in NODE_INDEX_BY_PREFIX[prefix]:
            if token_index < len(tokens):
                old_node = tokens[token_index]
                candidates.append(
                    {
                        "line_index": line_index,
                        "token_index": token_index,
                        "device": tokens[0],
                        "old_node": old_node,
                        "candidate_new_nodes": sorted(node for node in existing_nodes if node != old_node),
                    }
                )
    return [cand for cand in candidates if cand["candidate_new_nodes"]]


def candidate_value_edits(lines: list[str]) -> list[dict]:
    candidates: list[dict] = []
    for line_index, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix in {"R", "C", "V", "I"} and len(tokens) == 4:
            candidates.append(
                {
                    "line_index": line_index,
                    "device": tokens[0],
                    "old_value": tokens[3],
                }
            )
        elif prefix == "M" and len(tokens) >= 7:
            for idx, token in enumerate(tokens[6:], start=6):
                lower = token.lower()
                if lower.startswith("w=") or lower.startswith("l="):
                    candidates.append(
                        {
                            "line_index": line_index,
                            "device": tokens[0],
                            "token_index": idx,
                            "old_value": token.split("=", 1)[1],
                            "param": token.split("=", 1)[0].lower(),
                        }
                    )
                    break
    return candidates


def mutate_connection(lines: list[str], rng: random.Random) -> tuple[list[str], dict]:
    candidates = candidate_connection_edits(lines)
    if not candidates:
        raise ValueError("No connection-edit candidates for negative equivalence generation")
    chosen = rng.choice(candidates)
    new_node = rng.choice(chosen["candidate_new_nodes"])
    updated = list(lines)
    tokens = updated[chosen["line_index"]].split()
    tokens[chosen["token_index"]] = new_node
    updated[chosen["line_index"]] = " ".join(tokens)
    return updated, {
        "negative_strategy": "change_connection",
        "device": chosen["device"],
        "old_node": chosen["old_node"],
        "new_node": new_node,
    }


def mutate_value(lines: list[str], rng: random.Random) -> tuple[list[str], dict]:
    candidates = candidate_value_edits(lines)
    if not candidates:
        raise ValueError("No value-edit candidates for negative equivalence generation")
    chosen = rng.choice(candidates)
    updated = list(lines)
    tokens = updated[chosen["line_index"]].split()
    old_value = chosen["old_value"]
    lo = old_value.lower()
    if old_value.replace(".", "", 1).isdigit():
        new_value = "2" if old_value != "2" else "3"
    elif lo.endswith("meg"):
        new_value = "2meg" if lo != "2meg" else "1meg"
    elif lo.endswith("k"):
        new_value = "20k" if lo != "20k" else "10k"
    elif lo.endswith("m"):
        new_value = "2m" if lo != "2m" else "1m"
    elif lo.endswith("u"):
        new_value = "2u" if lo != "2u" else "4u"
    elif lo.endswith("n"):
        # Double the numeric part, keep the unit suffix
        num = old_value[:-1]
        new_value = f"{float(num) * 2:.6g}n" if num.replace(".", "", 1).isdigit() else "1n"
    elif lo.endswith("p"):
        new_value = "2p" if lo != "2p" else "1p"
    elif lo.endswith("f"):
        new_value = "2f" if lo != "2f" else "1f"
    else:
        new_value = "1.2"
    if "param" in chosen:
        tokens[chosen["token_index"]] = f"{chosen['param']}={new_value}"
    else:
        tokens[3] = new_value
    updated[chosen["line_index"]] = " ".join(tokens)
    return updated, {
        "negative_strategy": "change_scalar_value",
        "device": chosen["device"],
        "old_value": old_value,
        "new_value": new_value,
    }


def build_case_json(case_id: str, case_dir: Path, positive_transform_info: dict, negative_info: dict, prompt_variant: int) -> dict:
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_equivalence_judgment_negative",
        "representation": "spice_netlist_pair",
        "source_artifact": {
            "path": str(case_dir / "netlist_a.sp"),
            "format": "spice",
            "encoding": "utf-8",
        },
        "expected_artifact": {
            "path": str(case_dir / "netlist_b.sp"),
            "format": "spice",
            "encoding": "utf-8",
        },
        "edit_intent": {
            "instruction": PROMPT_TEMPLATES[prompt_variant % len(PROMPT_TEMPLATES)],
            "dialect": "spice",
            "structured_targets": [
                {
                    "kind": "equivalence_judgment",
                    "expected_answer": "no",
                    "equivalent": False,
                }
            ],
        },
        "editable_region": {
            "mode": "entire_artifact",
            "description": "Judgment family; no editable region applies because the task is pairwise equivalence classification.",
        },
        "protected_region": {
            "mode": "entire_artifact",
            "description": "Judgment family; both paired artifacts are fixed reference inputs.",
        },
        "oracle_ref": {
            "id": "oracle.equivalence_label",
            "version": "0.1.0",
        },
        "constraints": {
            "normalization_policy": "pairwise_equivalence_v0",
            "required_checks": ["label_match"],
            "forbidden_transforms": ["free_form_explanation", "multi_token_answer"],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "equivalence_judgment", "generated", "tier_basic", "negative", negative_info["negative_strategy"]],
            "difficulty": "unlabeled",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated negative equivalence-judgment case.",
        },
        "judgment_label": {
            "equivalent": False,
            "expected_answer": "no",
        },
        "generator": {
            "base_group": "001",
            "task_template": "equivalence_judgment_negative",
            "strategy": f"{positive_transform_info.get('strategy', 'positive_base')}+{negative_info['negative_strategy']}",
            "prompt_variant": prompt_variant,
            "positive_transform_info": positive_transform_info,
            "negative_transform_info": negative_info,
        },
        "notes": "Netlist B starts from an equivalent transform of netlist A and then applies one controlled non-equivalent mutation.",
    }


def validate_negative_pair(
    lines_a: list[str],
    lines_b: list[str],
    positive_transform_info: dict,
) -> None:
    """Raise if netlist B is *not* meaningfully different from netlist A.

    The negative case must apply the positive rename plus exactly one
    semantically-distinguishing mutation. We inverse-rename netlist B and
    require at least one IR diagnostic vs. netlist A. If the inverse-renamed
    form matches A, the mutation either failed to take effect or is invisible
    to the IR comparator (e.g., a no-op edit).
    """
    unrenamed_b = apply_inverse_rename(
        lines_b,
        positive_transform_info["device_rename_map"],
        positive_transform_info["node_rename_map"],
    )
    diagnostics = _ir_compare_diagnostics(
        "\n".join(lines_a) + "\n",
        "\n".join(unrenamed_b) + "\n",
    )
    if not diagnostics:
        raise ValueError(
            "Negative equivalence case failed self-validation: after inverse-renaming "
            "netlist B, IR is identical to netlist A. The negative mutation produced no observable difference."
        )


def generate(input_path: Path, output_root: Path, seed: int) -> list[Path]:
    rng = random.Random(seed)
    blocks = split_blocks(input_path.read_text(encoding="utf-8"))
    created: list[Path] = []
    for index, block in enumerate(blocks, start=1):
        case_id = parse_case_id(block, index)
        case_dir = output_root / case_id
        case_dir.mkdir(parents=True, exist_ok=True)

        netlist_b_pos, positive_transform_info = transform_equivalent_netlist(block, rng)
        # First validate the equivalent base; surfacing rename-pipeline bugs early.
        validate_positive_pair(block, netlist_b_pos, positive_transform_info)
        strategy = rng.choice(NEGATIVE_STRATEGIES)
        if strategy == "change_connection":
            netlist_b, negative_info = mutate_connection(netlist_b_pos, rng)
        else:
            netlist_b, negative_info = mutate_value(netlist_b_pos, rng)
        validate_negative_pair(block, netlist_b, positive_transform_info)
        positive_transform_info = dict(positive_transform_info)
        positive_transform_info["strategy"] = "rename_devices_rename_nodes_reorder_lines"
        prompt_variant = rng.randrange(len(PROMPT_TEMPLATES))

        write_text(case_dir / "netlist_a.sp", block)
        write_text(case_dir / "netlist_b.sp", netlist_b)
        case_json = build_case_json(case_id, case_dir, positive_transform_info, negative_info, prompt_variant)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate negative equivalence_judgment benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_equivalence_negative", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
