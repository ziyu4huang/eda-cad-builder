#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path


INSTRUCTION_TEMPLATES = [
    "Inline-expand instance {instance_name} of subckt {subckt_name} into equivalent top-level device statements while preserving netlist semantics.\n"
    "Constraints:\n"
    "- Device names in the expanded block use `<name>_<instance_tag>`.\n"
    "- Instance tag for this expansion: `{instance_tag}`.\n"
    "- Internal node names are preserved; only formal ports are mapped positionally to the instance's actual nodes.\n"
    "- Global nodes such as `0`, `gnd!`, `vdd!`, and `vss!` remain unchanged.\n"
    "- Ensure no unreferenced `{subckt_name}` definition remains after expansion.\n"
    "- Keep all unrelated statements unchanged.",

    "Produce a semantics-equivalent flattened netlist for call {instance_name} of subckt {subckt_name}.\n"
    "Constraints:\n"
    "- Inlined device naming must follow `<name>_<instance_tag>`.\n"
    "- Instance tag for this expansion: `{instance_tag}`.\n"
    "- Port mapping is positional from subckt formals to instance actuals; non-port internal nodes are kept as-is.\n"
    "- Preserve global nodes (`0`, `gnd!`, `vdd!`, `vss!`).\n"
    "- Remove any now-unreferenced `{subckt_name}` subckt definition.\n"
    "- Do not modify unrelated statements.",

    "Flatten hierarchical call {instance_name} ({subckt_name}) into top-level devices with equivalent connectivity.\n"
    "Constraints:\n"
    "- Expanded device names follow `<name>_<instance_tag>`.\n"
    "- Instance tag for this expansion: `{instance_tag}`.\n"
    "- Apply only positional formal-to-actual port mapping; keep internal non-port nodes unchanged.\n"
    "- Keep global nodes (`0`, `gnd!`, `vdd!`, `vss!`) unchanged.\n"
    "- Ensure there is no leftover unreferenced `{subckt_name}` definition.\n"
    "- Preserve all unrelated statements.",
]
OUTPUT_COMPLETENESS_HINT = "Output must be a complete netlist ending with .end and preserving all non-target statements verbatim."

GLOBAL_NODES = {"0", "gnd", "gnd!", "vdd", "vdd!", "vss", "vss!"}

SIMPLE_DEVICE_NODE_COUNTS = {
    "m": 4,
    "r": 2,
    "c": 2,
    "v": 2,
}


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
            label = label.split(" - ", 1)[0].strip()
            return label.split()[0]
    return f"example_case_{index:03d}"


def parse_subckt_candidates(lines: list[str]) -> list[dict]:
    candidates: list[dict] = []
    subckts: list[dict] = []
    current: dict | None = None

    for line_index, line in enumerate(lines):
        stripped = line.strip()
        lower = stripped.lower()
        if lower.startswith(".subckt "):
            tokens = stripped.split()
            if len(tokens) < 3:
                current = None
                continue
            current = {
                "start_index": line_index,
                "name": tokens[1],
                "ports": tokens[2:],
                "body": [],
                "body_indices": [],
            }
            subckts.append(current)
            continue
        if current is not None:
            if lower.startswith(".ends"):
                current["end_index"] = line_index
                current = None
            else:
                current["body"].append(stripped)
                current["body_indices"].append(line_index)

    for subckt in subckts:
        if "end_index" not in subckt:
            continue
        body = subckt["body"]
        if not body:
            continue
        if not body_is_supported(body):
            continue
        instance_records: list[dict] = []
        for idx, line in enumerate(lines):
            if subckt["start_index"] <= idx <= subckt["end_index"]:
                continue
            stripped = line.strip()
            if not stripped or stripped[0].upper() != "X":
                continue
            tokens = stripped.split()
            if len(tokens) < 3:
                continue
            if tokens[-1].lower() != subckt["name"].lower():
                continue
            actual_nodes = tokens[1:-1]
            if len(actual_nodes) != len(subckt["ports"]):
                continue
            instance_records.append(
                {
                    "line_index": idx,
                    "instance_name": tokens[0],
                    "actual_nodes": actual_nodes,
                }
            )
        if len(instance_records) < 1:
            continue
        remove_subckt_definition = len(instance_records) == 1
        for inst_idx, selected_instance in enumerate(instance_records, start=1):
            candidates.append(
                {
                    "subckt_name": subckt["name"],
                    "ports": subckt["ports"],
                    "start_index": subckt["start_index"],
                    "end_index": subckt["end_index"],
                    "body": body,
                    "instance_index": selected_instance["line_index"],
                    "instance_name": selected_instance["instance_name"],
                    "actual_nodes": selected_instance["actual_nodes"],
                    "instance_tag": f"sub{inst_idx}",
                    "subckt_instance_count": len(instance_records),
                    "remove_subckt_definition": remove_subckt_definition,
                }
            )
    return candidates


def body_is_supported(body: list[str]) -> bool:
    for line in body:
        stripped = line.strip()
        if not stripped:
            return False
        leader = stripped[0].upper()
        if leader in {"*", ".", "+", "X"}:
            return False
        tokens = stripped.split()
        if len(tokens) < 2:
            return False
        device_kind = tokens[0][0].lower()
        node_count = SIMPLE_DEVICE_NODE_COUNTS.get(device_kind)
        if node_count is None:
            return False
        minimum_tokens = 1 + node_count + (1 if device_kind == "m" else 1)
        if len(tokens) < minimum_tokens:
            return False
    return True


def unique_prefixed_name(prefix: str, original: str, used_names: set[str]) -> str:
    # Naming rule (must match prompt):
    #   <name> -> <name>_<instance_tag>, e.g. MM2_sub1
    name = original
    tag = prefix if prefix else "sub"
    base = f"{name}_{tag}"
    candidate = base
    counter = 2
    while candidate in used_names:
        candidate = f"{base}_{counter}"
        counter += 1
    used_names.add(candidate)
    return candidate


def is_global_node(node: str) -> bool:
    return node.strip().lower() in GLOBAL_NODES


def flatten_device_line(
    line: str,
    port_map: dict[str, str],
    node_map: dict[str, str],
    used_device_names: set[str],
    instance_prefix: str,
) -> str:
    tokens = line.split()
    original_name = tokens[0]
    device_kind = original_name[0].lower()
    node_count = SIMPLE_DEVICE_NODE_COUNTS[device_kind]

    flattened_name = unique_prefixed_name(instance_prefix, original_name, used_device_names)
    rewritten_nodes: list[str] = []
    for node in tokens[1 : 1 + node_count]:
        if is_global_node(node):
            rewritten_nodes.append(node)
        elif node.lower() in port_map:
            rewritten_nodes.append(port_map[node.lower()])
        else:
            # Preserve internal node names; only formal ports are rewritten to
            # actual instance nodes.
            rewritten_nodes.append(node)

    rewritten_tokens = [flattened_name, *rewritten_nodes, *tokens[1 + node_count :]]
    return " ".join(rewritten_tokens)


def inline_expand(lines: list[str], candidate: dict) -> tuple[list[str], list[str], dict[str, str], dict[str, str]]:
    port_map = {port.lower(): actual for port, actual in zip(candidate["ports"], candidate["actual_nodes"], strict=True)}
    # Kept for backward-compatible case metadata shape; no internal-node
    # rewriting is performed, so this map remains empty.
    node_map: dict[str, str] = {}
    used_device_names: set[str] = existing_top_level_device_names(lines, candidate)
    instance_prefix = candidate.get("instance_tag", "sub")

    flattened_devices = [
        flatten_device_line(line, port_map, node_map, used_device_names, instance_prefix)
        for line in candidate["body"]
    ]

    updated: list[str] = []
    for idx, line in enumerate(lines):
        if candidate.get("remove_subckt_definition") and candidate["start_index"] <= idx <= candidate["end_index"]:
            continue
        if idx == candidate["instance_index"]:
            updated.extend(flattened_devices)
            continue
        updated.append(line)

    return updated, flattened_devices, port_map, node_map


def existing_top_level_device_names(lines: list[str], candidate: dict) -> set[str]:
    names: set[str] = set()
    for idx, line in enumerate(lines):
        if candidate["start_index"] <= idx <= candidate["end_index"]:
            continue
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        if tokens:
            leader = tokens[0]
            if leader[0].upper() != "X":
                names.add(leader)
    return names


def build_case_json(
    case_id: str,
    case_dir: Path,
    candidate: dict,
    flattened_devices: list[str],
    port_map: dict[str, str],
    node_map: dict[str, str],
    instruction_variant: int,
) -> dict:
    remove_subckt_definition = bool(candidate.get("remove_subckt_definition", True))
    instance_tag = candidate.get("instance_tag", "sub")
    instruction = INSTRUCTION_TEMPLATES[instruction_variant % len(INSTRUCTION_TEMPLATES)].format(
        instance_name=candidate["instance_name"],
        subckt_name=candidate["subckt_name"],
        instance_tag=instance_tag,
    )
    instruction = f"{instruction}\n{OUTPUT_COMPLETENESS_HINT}"
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_subckt_inline_expand",
        "representation": "spice_netlist",
        "source_artifact": {
            "path": str(case_dir / "source.sp"),
            "format": "spice",
            "encoding": "utf-8",
        },
        "expected_artifact": {
            "path": str(case_dir / "expected.sp"),
            "format": "spice",
            "encoding": "utf-8",
        },
        "edit_intent": {
            "instruction": instruction,
            "dialect": "spice",
            "structured_targets": [
                {
                    "kind": "subckt_inline_expand",
                    "subckt_name": candidate["subckt_name"],
                    "instance_name": candidate["instance_name"],
                    "formal_ports": candidate["ports"],
                    "actual_nodes": candidate["actual_nodes"],
                    "flattened_device_count": len(flattened_devices),
                    "remove_subckt_definition": remove_subckt_definition,
                    "subckt_instance_count": candidate.get("subckt_instance_count", 1),
                }
            ],
        },
        "editable_region": {
            "mode": "custom",
            "selectors": [
                {"scope": "subckt_definition", "name": candidate["subckt_name"]},
                {"scope": "subckt_instance_call", "name": candidate["instance_name"]},
            ],
            "description": "The selected subckt instance call must be replaced by flattened devices. The referenced subckt definition may be removed only if unused after the edit.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_except_target_subckt_block_and_instance"}],
            "description": "All unrelated top-level statements and non-target subckts must remain unchanged.",
        },
        "oracle_ref": {"id": "oracle.ir_match", "version": "0.1.0"},
        "constraints": {
            "normalization_policy": "spice_ir_v0",
            "required_checks": ["ir_match"],
            "forbidden_transforms": ["device_drop", "statement_reorder_with_semantic_change", "dialect_translation"],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "subckt_inline_expand", "generated", "tier_extended", "l3"],
            "difficulty": "L3",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated subckt inline-expand case.",
        },
        "generator": {
            "base_group": "subckt_seed",
            "task_template": "subckt_inline_expand",
            "strategy": "flatten_single_instance_simple_subckt",
            "instruction_variant": instruction_variant,
            "transform_info": {
                "port_map": port_map,
                "internal_node_map": node_map,
                "flattened_devices": flattened_devices,
            },
        },
        "notes": f"Generated subckt inline-expand case flattening {candidate['instance_name']} of {candidate['subckt_name']} into top-level devices.",
    }


def write_text(path: Path, lines: list[str]) -> None:
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def generate(input_path: Path, output_root: Path, seed: int) -> list[Path]:
    rng = random.Random(seed)
    blocks = split_blocks(input_path.read_text(encoding="utf-8"))
    created: list[Path] = []
    seen_subckt_names: set[str] = set()
    for index, block in enumerate(blocks, start=1):
        case_id = parse_case_id(block, index)
        candidates = parse_subckt_candidates(block)
        if not candidates:
            continue
        unseen = [c for c in candidates if c["subckt_name"].lower() not in seen_subckt_names]
        if not unseen:
            continue
        candidate = rng.choice(unseen)
        seen_subckt_names.add(candidate["subckt_name"].lower())
        expected_lines, flattened_devices, port_map, node_map = inline_expand(block, candidate)
        instruction_variant = rng.randrange(len(INSTRUCTION_TEMPLATES))

        case_dir = output_root / case_id
        case_dir.mkdir(parents=True, exist_ok=True)
        write_text(case_dir / "source.sp", block)
        write_text(case_dir / "expected.sp", expected_lines)
        case_json = build_case_json(
            case_id,
            case_dir,
            candidate,
            flattened_devices,
            port_map,
            node_map,
            instruction_variant,
        )
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate subckt_inline_expand benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_subckt_inline_expand", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
