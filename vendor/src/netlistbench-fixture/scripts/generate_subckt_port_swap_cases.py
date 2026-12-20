#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path


INSTRUCTION_TEMPLATES = [
    # Index 0: rename_subckt (kept for compound-edit-sequence generator compatibility)
    "Rename subckt {old_name} to {new_name}, and update every X-instance that calls {old_name} to call {new_name}. Do not modify any other statement.",
    # Index 1–3: swap_ports variants (generated cases use index 1, 2, or 3)
    "In the .subckt {subckt_name} definition line, swap the positions of port {port_a} and port {port_b} in the port list. "
    "Update all X-instance calls of {subckt_name} accordingly. "
    "Do not change any device statements inside the subckt body. "
    "Do not modify any other statement.",

    "Reorder the port interface of subckt {subckt_name}: exchange the positions of {port_a} and {port_b} in the .subckt header. "
    "Update every X-instance call of {subckt_name} to match the new port order. "
    "The internal device connections of {subckt_name} must remain exactly unchanged. "
    "Do not modify any other statement.",

    "In the .subckt {subckt_name} header, swap {port_a} and {port_b} in the port list. "
    "Update every X-instance call of {subckt_name} as needed. "
    "The device connections inside the subckt body must not change. "
    "Do not modify any other statement.",
]
OUTPUT_COMPLETENESS_HINT = "Output must be a complete netlist ending with .end and preserving all non-target statements verbatim."

# Indices of swap-port template variants (used by standalone generator)
_SWAP_TEMPLATE_INDICES = [1, 2, 3]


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


def find_subckt_candidates(lines: list[str]) -> list[dict]:
    candidates: list[dict] = []
    all_subckt_names: list[str] = []
    for line in lines:
        stripped = line.strip()
        lower = stripped.lower()
        if not lower.startswith(".subckt "):
            continue
        tokens = stripped.split()
        if len(tokens) >= 2:
            all_subckt_names.append(tokens[1])

    for line_index, line in enumerate(lines):
        stripped = line.strip()
        lower = stripped.lower()
        if lower.startswith(".subckt "):
            tokens = stripped.split()
            if len(tokens) >= 2:
                subckt_name = tokens[1]
                ports = tokens[2:]
                instance_indices: list[int] = []
                for idx, candidate_line in enumerate(lines):
                    cstrip = candidate_line.strip()
                    if not cstrip or cstrip[0].upper() != "X":
                        continue
                    ctokens = cstrip.split()
                    if ctokens and ctokens[-1].lower() == subckt_name.lower():
                        # Require 1 node per port for port-order operations.
                        node_count = len(ctokens) - 2
                        if node_count != len(ports):
                            continue
                        instance_indices.append(idx)
                if instance_indices:
                    candidates.append(
                        {
                            "line_index": line_index,
                            "subckt_name": subckt_name,
                            "ports": ports,
                            "instance_indices": instance_indices,
                            "all_subckt_names": all_subckt_names,
                        }
                    )
    return candidates


def pick_new_subckt_name(existing_names: list[str], old_name: str, rng: random.Random) -> str:
    existing = {n.lower() for n in existing_names}
    base = f"{old_name}_r"
    if base.lower() not in existing:
        return base
    for k in range(2, 512):
        cand = f"{old_name}_r{k}"
        if cand.lower() not in existing:
            return cand
    return f"{old_name}_r_{rng.getrandbits(16):04x}"


def rename_subckt(lines: list[str], candidate: dict, new_name: str) -> list[str]:
    updated = list(lines)
    header_tokens = updated[candidate["line_index"]].split()
    header_tokens[1] = new_name
    updated[candidate["line_index"]] = " ".join(header_tokens)

    for instance_index in candidate["instance_indices"]:
        tokens = updated[instance_index].split()
        tokens[-1] = new_name
        updated[instance_index] = " ".join(tokens)
    return updated


def swap_ports(lines: list[str], candidate: dict, port_a: str, port_b: str) -> list[str]:
    updated = list(lines)
    ports = list(candidate["ports"])
    try:
        idx_a = ports.index(port_a)
        idx_b = ports.index(port_b)
    except ValueError:
        return updated
    if idx_a == idx_b:
        return updated
    # Update .subckt header.
    header_tokens = updated[candidate["line_index"]].split()
    port_start = 2
    header_ports = header_tokens[port_start:]
    if len(header_ports) != len(ports):
        return updated
    header_ports[idx_a], header_ports[idx_b] = header_ports[idx_b], header_ports[idx_a]
    header_tokens = header_tokens[:port_start] + header_ports
    updated[candidate["line_index"]] = " ".join(header_tokens)

    # Update every instance by swapping corresponding node arguments.
    for instance_index in candidate["instance_indices"]:
        tokens = updated[instance_index].split()
        node_start = 1
        nodes = tokens[node_start:-1]
        if len(nodes) != len(ports):
            continue
        nodes[idx_a], nodes[idx_b] = nodes[idx_b], nodes[idx_a]
        tokens = tokens[:node_start] + nodes + tokens[-1:]
        updated[instance_index] = " ".join(tokens)
    return updated


def build_case_json(case_id: str, case_dir: Path, instruction: str, structured_targets: list[dict], editable_selectors: list[dict], notes: str, instruction_variant: int = 1) -> dict:
    instruction = f"{instruction}\n{OUTPUT_COMPLETENESS_HINT}"
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_subckt_port_swap",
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
            "structured_targets": structured_targets,
        },
        "editable_region": {
            "mode": "custom",
            "selectors": editable_selectors,
            "description": "Only the selected subckt port order and its instance call sites may change.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_except_target_subckt_ports_and_instances"}],
            "description": "All non-target statements and connections must remain unchanged.",
        },
        "oracle_ref": {"id": "oracle.ir_match", "version": "0.1.0"},
        "constraints": {
            "normalization_policy": "spice_ir_v0",
            "required_checks": ["ir_match"],
            "forbidden_transforms": ["device_rename", "statement_reorder_with_semantic_change", "dialect_translation"],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "subckt_port_swap", "generated", "tier_basic", "l2"],
            "difficulty": "L2",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated subckt-port-swap case.",
        },
        "generator": {
            "base_group": "subckt_seed",
            "task_template": "subckt_port_swap",
            "strategy": "swap_ports",
            "instruction_variant": instruction_variant,
        },
        "notes": notes,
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

        candidates = find_subckt_candidates(block)
        swap_candidates = [c for c in candidates if len(c["ports"]) >= 2]
        if not swap_candidates:
            raise ValueError(f"No subckt-port-swap candidates (≥2 ports) found in block {case_id}")
        selected = rng.choice(swap_candidates)

        subckt_name = selected["subckt_name"]
        ports = list(selected["ports"])
        idx_a, idx_b = rng.sample(range(len(ports)), 2)
        port_a, port_b = ports[idx_a], ports[idx_b]
        expected_lines = swap_ports(block, selected, port_a, port_b)
        tmpl_idx = rng.choice(_SWAP_TEMPLATE_INDICES)
        instruction = INSTRUCTION_TEMPLATES[tmpl_idx].format(subckt_name=subckt_name, port_a=port_a, port_b=port_b, old_name=subckt_name, new_name=subckt_name)
        structured_targets = [
            {
                "kind": "subckt_port_swap",
                "subckt_name": subckt_name,
                "port_a": port_a,
                "port_b": port_b,
                "affected_instance_count": len(selected["instance_indices"]),
            }
        ]
        editable_selectors = [
            {"scope": "subckt_ports", "name": subckt_name},
            {"scope": "subckt_instance_nodes", "name": subckt_name},
        ]
        notes = f"Swapped ports {port_a} and {port_b} in {subckt_name} and swapped corresponding instance nodes."

        write_text(case_dir / "source.sp", block)
        write_text(case_dir / "expected.sp", expected_lines)
        case_json = build_case_json(case_id, case_dir, instruction, structured_targets, editable_selectors, notes, instruction_variant=tmpl_idx)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate subckt_port_swap benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_subckt_port_swap", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
