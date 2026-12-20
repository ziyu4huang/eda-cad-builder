#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path


SPECIAL_NODES = {"0", "gnd", "gnd!", "vdd", "vdd!", "vss", "vss!"}
NODE_INDEX_BY_PREFIX = {
    "M": [1, 2, 3, 4],
    "R": [1, 2],
    "C": [1, 2],
    "L": [1, 2],
    "V": [1, 2],
    "I": [1, 2],
    "D": [1, 2],
}
SUPPORTED_PREFIXES = set(NODE_INDEX_BY_PREFIX)

PROMPT_TEMPLATES = [
    "Decide whether netlist A and netlist B describe the same SPICE circuit. "
    "Equivalence is determined by the circuit graph: same set of devices, same parameter values, "
    "and the same device-to-net connectivity. Device instance names, internal node names, and "
    "statement order are NOT significant. Answer only yes or no.",

    "Compare the two netlists at the circuit level. They are equivalent if and only if every device "
    "has a matching counterpart with identical kind, parameter values, and pin-by-pin connections, "
    "regardless of device or node naming and statement ordering. Answer only yes or no.",

    "Are netlist A and netlist B the same circuit? Two netlists are equivalent when their device-net "
    "graphs are identical up to renaming of device instances and internal nodes; reordering of "
    "statements is also irrelevant. Any change to a connection or a parameter value breaks equivalence. "
    "Answer only yes or no.",
]


def _shuffle_labels_non_identity(labels: list[str], rng: random.Random) -> list[str]:
    shuffled = list(labels)
    rng.shuffle(shuffled)
    if len(shuffled) <= 1:
        return shuffled
    if shuffled == labels:
        # Retry a few times; if we still land on identity, use a simple rotation.
        for _ in range(8):
            rng.shuffle(shuffled)
            if shuffled != labels:
                return shuffled
        return shuffled[1:] + shuffled[:1]
    return shuffled


def split_blocks(text: str) -> list[list[str]]:
    blocks: list[list[str]] = []
    current: list[str] = []
    for raw_line in text.splitlines():
        line = raw_line.rstrip()
        if not line.strip():
            if current:
                blocks.append(current)
                current = []
            continue
        current.append(line)
    if current:
        blocks.append(current)
    return blocks


def parse_case_id(lines: list[str], index: int) -> str:
    first = lines[0].strip()
    if first.startswith("*"):
        label = first[1:].strip()
        if label:
            return label
    return f"example_case_{index:03d}"


def rename_devices(lines: list[str], rng: random.Random) -> tuple[list[str], dict[str, str]]:
    # Build a deterministic-but-randomized bijection within each device prefix
    # group so the model cannot infer original order from EQ indices.
    devices_by_prefix: dict[str, list[str]] = {}
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        old_name = tokens[0]
        prefix = old_name[0].upper()
        devices_by_prefix.setdefault(prefix, []).append(old_name)

    device_map: dict[str, str] = {}
    for prefix, old_names in devices_by_prefix.items():
        shuffled_targets = _shuffle_labels_non_identity(
            [f"{prefix}EQ{index:03d}" for index in range(1, len(old_names) + 1)],
            rng,
        )
        for old_name, new_name in zip(old_names, shuffled_targets, strict=True):
            device_map[old_name] = new_name

    updated: list[str] = []
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            updated.append(line)
            continue
        tokens = stripped.split()
        tokens[0] = device_map[tokens[0]]
        updated.append(" ".join(tokens))
    return updated, device_map


def collect_nodes(lines: list[str]) -> list[str]:
    """Collect every node name referenced anywhere a node is allowed to appear.

    Includes:
    - device-line node positions (M/R/C/V/I/D)
    - X-instance actual node refs (tokens[1:-1]; tokens[-1] is the subckt name)
    - .SUBCKT header port names (tokens[2:]; tokens[1] is the subckt name)
    Subckt names themselves are NOT collected so the rename pipeline cannot
    accidentally treat a subckt name as a node.
    """
    found: list[str] = []
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("*"):
            continue
        if stripped.lower().startswith(".subckt"):
            tokens = stripped.split()
            for port in tokens[2:]:
                if port not in found:
                    found.append(port)
            continue
        if stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix == "X":
            for node in tokens[1:-1]:
                if node not in found:
                    found.append(node)
            continue
        if prefix not in SUPPORTED_PREFIXES:
            continue
        for token_index in NODE_INDEX_BY_PREFIX[prefix]:
            if token_index < len(tokens):
                node = tokens[token_index]
                if node not in found:
                    found.append(node)
    return found


def _apply_node_map_to_line(line: str, node_map: dict[str, str]) -> str:
    """Apply node_map to the node-bearing positions of a single line.

    Mirrors collect_nodes' position policy. Lines that bear no nodes
    (comments, .end, .model, .global, .ic, ...) are returned unchanged.
    """
    stripped = line.strip()
    if not stripped or stripped.startswith("*"):
        return line
    if stripped.lower().startswith(".subckt"):
        tokens = stripped.split()
        for i in range(2, len(tokens)):
            if tokens[i] in node_map:
                tokens[i] = node_map[tokens[i]]
        return " ".join(tokens)
    if stripped.startswith("."):
        return line
    tokens = stripped.split()
    prefix = tokens[0][0].upper()
    if prefix == "X":
        for i in range(1, len(tokens) - 1):
            if tokens[i] in node_map:
                tokens[i] = node_map[tokens[i]]
        return " ".join(tokens)
    if prefix in SUPPORTED_PREFIXES:
        for token_index in NODE_INDEX_BY_PREFIX[prefix]:
            if token_index < len(tokens) and tokens[token_index] in node_map:
                tokens[token_index] = node_map[tokens[token_index]]
        return " ".join(tokens)
    return line


def rename_nodes(lines: list[str], rng: random.Random) -> tuple[list[str], dict[str, str]]:
    eligible = [node for node in collect_nodes(lines) if node.lower() not in SPECIAL_NODES]
    shuffled_targets = _shuffle_labels_non_identity(
        [f"n_eq_{index:03d}" for index in range(1, len(eligible) + 1)],
        rng,
    )
    node_map = {old: new for old, new in zip(eligible, shuffled_targets, strict=True)}
    updated = [_apply_node_map_to_line(line, node_map) for line in lines]
    return updated, node_map


def apply_inverse_rename(
    lines: list[str],
    device_map: dict[str, str],
    node_map: dict[str, str],
) -> list[str]:
    """Reverse a (device_map, node_map) rename so the result is in netlist A's namespace.

    Used by the generation-time validator to check that netlist B differs from
    netlist A only by the recorded rename (positive cases) or by the rename
    plus exactly one negative mutation (negative cases).
    """
    inv_dev = {new: old for old, new in device_map.items()}
    inv_nod = {new: old for old, new in node_map.items()}
    out: list[str] = []
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("*"):
            out.append(line)
            continue
        if stripped.lower().startswith(".subckt") or stripped.startswith("."):
            # SUBCKT headers carry node refs but never device names; everything
            # else starting with '.' has neither.
            out.append(_apply_node_map_to_line(line, inv_nod))
            continue
        tokens = stripped.split()
        if tokens[0] in inv_dev:
            tokens[0] = inv_dev[tokens[0]]
        out.append(_apply_node_map_to_line(" ".join(tokens), inv_nod))
    return out


def reorder_device_lines(lines: list[str], rng: random.Random) -> list[str]:
    comments: list[str] = []
    top_level_devices: list[str] = []
    top_level_directives: list[str] = []
    subckt_blocks: list[dict[str, list[str] | str]] = []
    end_directives: list[str] = []

    in_subckt = False
    current_subckt: dict[str, list[str] | str] | None = None

    for line in lines:
        stripped = line.strip()
        if not stripped:
            continue
        if stripped.startswith("*"):
            comments.append(line)
            continue

        lowered = stripped.lower()
        if lowered.startswith(".subckt"):
            if in_subckt:
                raise ValueError("Nested .subckt definitions are not supported during equivalence transform")
            in_subckt = True
            current_subckt = {"header": line, "devices": [], "directives": []}
            subckt_blocks.append(current_subckt)
            continue

        if lowered.startswith(".ends"):
            if not in_subckt or current_subckt is None:
                raise ValueError(".ends without matching .subckt during equivalence transform")
            current_subckt["footer"] = line
            in_subckt = False
            current_subckt = None
            continue

        if in_subckt:
            assert current_subckt is not None
            if stripped.startswith("."):
                current_subckt["directives"].append(line)
            else:
                current_subckt["devices"].append(line)
            continue

        if lowered == ".end":
            end_directives.append(line)
            continue

        if stripped.startswith("."):
            top_level_directives.append(line)
        else:
            top_level_devices.append(line)

    if in_subckt:
        raise ValueError("Missing .ends for active .subckt during equivalence transform")

    rng.shuffle(top_level_devices)
    for block in subckt_blocks:
        rng.shuffle(block["devices"])

    reordered = list(comments)
    reordered.extend(top_level_devices)
    for block in subckt_blocks:
        reordered.append(block["header"])
        reordered.extend(block["devices"])
        reordered.extend(block["directives"])
        reordered.append(block["footer"])
    reordered.extend(top_level_directives)
    reordered.extend(end_directives)
    return reordered


def transform_equivalent_netlist(lines: list[str], rng: random.Random) -> tuple[list[str], dict]:
    transformed, device_map = rename_devices(lines, rng)
    transformed, node_map = rename_nodes(transformed, rng)
    transformed = reorder_device_lines(transformed, rng)
    return transformed, {
        "device_rename_map": device_map,
        "node_rename_map": node_map,
        "statement_reordered": True,
    }


def _ir_compare_diagnostics(text_a: str, text_b: str) -> list[dict]:
    """Parse two netlist texts and compute IR-level diagnostics.

    Imports done lazily to avoid forcing eval_ir_match deps at import time.
    """
    try:
        from netlist_to_ir import parse_netlist_text
        from eval_ir_match import compare_ir
    except ModuleNotFoundError:  # pragma: no cover
        from scripts.netlist_to_ir import parse_netlist_text
        from scripts.eval_ir_match import compare_ir
    ir_a = parse_netlist_text(text_a)
    ir_b = parse_netlist_text(text_b)
    return compare_ir(ir_a, ir_b)


def validate_positive_pair(
    lines_a: list[str],
    lines_b: list[str],
    transform_info: dict,
) -> None:
    """Raise if netlist B is not equivalent to netlist A under the recorded rename.

    Inverse-renames netlist B back into netlist A's namespace and runs the IR
    comparator. A clean rename pipeline produces zero diagnostics.
    """
    unrenamed_b = apply_inverse_rename(
        lines_b,
        transform_info["device_rename_map"],
        transform_info["node_rename_map"],
    )
    diagnostics = _ir_compare_diagnostics(
        "\n".join(lines_a) + "\n",
        "\n".join(unrenamed_b) + "\n",
    )
    if diagnostics:
        raise ValueError(
            "Positive equivalence case failed self-validation: "
            "after inverse-renaming netlist B, IR still differs from netlist A. "
            f"First diagnostic: {diagnostics[0]}"
        )


def build_case_json(case_id: str, case_dir: Path, transform_info: dict, prompt_variant: int) -> dict:
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_equivalence_judgment",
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
                    "expected_answer": "yes",
                    "equivalent": True,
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
            "tags": ["spice", "equivalence_judgment", "generated", "tier_basic", "positive"],
            "difficulty": "unlabeled",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated positive equivalence-judgment case.",
        },
        "judgment_label": {
            "equivalent": True,
            "expected_answer": "yes",
        },
        "generator": {
            "base_group": "001",
            "task_template": "equivalence_judgment",
            "strategy": "rename_devices_rename_nodes_reorder_lines",
            "prompt_variant": prompt_variant,
            "transform_info": transform_info,
        },
        "notes": "Netlist B is generated from netlist A using semantics-preserving renaming and statement reordering.",
    }


def write_text(path: Path, lines: list[str]) -> None:
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def generate(input_path: Path, output_root: Path, seed: int) -> list[Path]:
    rng = random.Random(seed)
    blocks = split_blocks(input_path.read_text(encoding="utf-8"))
    created: list[Path] = []
    for index, block in enumerate(blocks, start=1):
        case_id = parse_case_id(block, index)
        case_dir = output_root / case_id
        case_dir.mkdir(parents=True, exist_ok=True)

        netlist_b, transform_info = transform_equivalent_netlist(block, rng)
        validate_positive_pair(block, netlist_b, transform_info)
        prompt_variant = rng.randrange(len(PROMPT_TEMPLATES))

        write_text(case_dir / "netlist_a.sp", block)
        write_text(case_dir / "netlist_b.sp", netlist_b)
        case_json = build_case_json(case_id, case_dir, transform_info, prompt_variant)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate positive equivalence_judgment benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_equivalence_judgment", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
