#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path

try:
    from eval_ir_match import spice_lines_are_noop
except ModuleNotFoundError:
    from scripts.eval_ir_match import spice_lines_are_noop


SUPPORTED_PREFIXES = {"M", "R", "C", "L", "V", "I", "D"}
NODE_INDEX_BY_PREFIX = {
    "M": [1, 2, 3, 4],
    "R": [1, 2],
    "C": [1, 2],
    "L": [1, 2],
    "V": [1, 2],
    "I": [1, 2],
    "D": [1, 2],
}
EXCLUDED_NODES = {"0", "gnd", "gnd!", "vdd", "vdd!", "vss", "vss!", "vcc", "vcc!"}


INSTRUCTION_TEMPLATES = [
    "Rename node {old_node} to {new_node} everywhere it appears in device connections.",
    "Change all device-connection references of node {old_node} to {new_node}.",
    "Update the netlist so that node {old_node} is renamed to {new_node} consistently across all device connections."
]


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


def collect_node_usage(lines: list[str]) -> dict[str, list[tuple[int, int, str]]]:
    usage: dict[str, list[tuple[int, int, str]]] = {}
    for line_index, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix not in SUPPORTED_PREFIXES:
            continue
        for token_index in NODE_INDEX_BY_PREFIX[prefix]:
            if token_index >= len(tokens):
                continue
            node = tokens[token_index]
            usage.setdefault(node, []).append((line_index, token_index, tokens[0]))
    return usage


_NET_LETTERS = [c for c in "abcdefghjklmnpqrstvwxyz"]  # omit i/o/u to avoid visual confusion


def next_new_node(usage: dict[str, list[tuple[int, int, str]]], rng: random.Random) -> str:
    existing = {node.lower() for node in usage}
    for letter in rng.sample(_NET_LETTERS, len(_NET_LETTERS)):
        candidate = f"net{letter}"
        if candidate not in existing and candidate not in EXCLUDED_NODES:
            return candidate
    for i in range(1, 1000):
        candidate = f"net{i}"
        if candidate not in existing and candidate not in EXCLUDED_NODES:
            return candidate
    raise RuntimeError("Failed to find a fresh node name after exhausting all candidates.")


def apply_node_rename(lines: list[str], old_node: str, new_node: str) -> tuple[list[str], list[str]]:
    updated = list(lines)
    affected_devices: list[str] = []
    for line_index, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix not in SUPPORTED_PREFIXES:
            continue
        changed = False
        for token_index in NODE_INDEX_BY_PREFIX[prefix]:
            if token_index < len(tokens) and tokens[token_index] == old_node:
                tokens[token_index] = new_node
                changed = True
        if changed:
            updated[line_index] = " ".join(tokens)
            affected_devices.append(tokens[0])
    return updated, affected_devices


def build_case_json(case_id: str, case_dir: Path, old_node: str, new_node: str, affected_devices: list[str], variant_index: int) -> dict:
    instruction = INSTRUCTION_TEMPLATES[variant_index % len(INSTRUCTION_TEMPLATES)].format(old_node=old_node, new_node=new_node)
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_rename_propagation",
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
                    "kind": "node_rename_propagation",
                    "old_node": old_node,
                    "new_node": new_node,
                    "affected_devices": affected_devices,
                }
            ],
        },
        "editable_region": {
            "mode": "custom",
            "selectors": [{"scope": "node_name", "node": old_node}],
            "description": "A single node name may be renamed consistently across all device-connection positions.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_except_target_node_references"}],
            "description": "All non-target tokens and all directives must remain unchanged.",
        },
        "oracle_ref": {"id": "oracle.ir_match", "version": "0.1.0"},
        "constraints": {
            "normalization_policy": "spice_ir_v0",
            "required_checks": ["ir_match"],
            "forbidden_transforms": ["device_rename", "statement_reorder_with_semantic_change", "dialect_translation"],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "rename_propagation", "generated", "tier_basic", "l1"],
            "difficulty": "L1",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated rename-propagation case.",
        },
        "generator": {
            "base_group": "001",
            "task_template": "rename_propagation",
            "strategy": "node_rename",
            "instruction_variant": variant_index,
        },
        "notes": f"Generated rename-propagation case renaming {old_node} to {new_node}.",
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

        usage = collect_node_usage(block)
        candidates = [node for node, refs in usage.items() if node.lower() not in EXCLUDED_NODES and len(refs) >= 2]
        if not candidates:
            raise ValueError(f"No rename-propagation node candidates found in block {case_id}")
        old_node = rng.choice(candidates)
        new_node = next_new_node(usage, rng)
        expected_lines, affected_devices = apply_node_rename(block, old_node, new_node)
        variant_index = rng.randrange(len(INSTRUCTION_TEMPLATES))

        if spice_lines_are_noop(block, expected_lines):
            print(f"  [skip] {case_id}: rename normalises to no-op, skipping block", flush=True)
            continue
        write_text(case_dir / "source.sp", block)
        write_text(case_dir / "expected.sp", expected_lines)
        case_json = build_case_json(case_id, case_dir, old_node, new_node, affected_devices, variant_index)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate randomized rename_propagation benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_rename_propagation", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
