#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path

try:
    from device_task_rules import DEVICE_REMOVE_RULE, render_remove_instruction
except ModuleNotFoundError:  # pragma: no cover
    from scripts.device_task_rules import DEVICE_REMOVE_RULE, render_remove_instruction


SUPPORTED_PREFIXES = {"M", "R", "C", "L", "V", "I", "D"}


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


def find_removable(lines: list[str]) -> list[dict]:
    removable: list[dict] = []
    excluded = {name.upper() for name in DEVICE_REMOVE_RULE["excluded_names"]}
    for idx, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        device = stripped.split()[0]
        if device[0].upper() not in SUPPORTED_PREFIXES:
            continue
        if device.upper() in excluded:
            continue
        removable.append({"line_index": idx, "device": device})
    return removable


def build_case_json(case_id: str, case_dir: Path, device: str, variant_index: int) -> dict:
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_device_remove",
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
            "instruction": render_remove_instruction(device, variant_index),
            "dialect": "spice",
            "structured_targets": [
                {
                    "kind": "device_remove",
                    "device": device,
                }
            ],
        },
        "editable_region": {
            "mode": "instance_ids",
            "selectors": [device],
            "description": f"Only device {device} may be removed.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_except_instance_ids", "instance_ids": [device]}],
            "description": "All remaining statements must remain unchanged.",
        },
        "oracle_ref": {
            "id": "oracle.ir_match",
            "version": "0.1.0",
        },
        "constraints": {
            "normalization_policy": "spice_ir_v0",
            "required_checks": ["ir_match"],
            "forbidden_transforms": ["device_rename", "statement_reorder_with_semantic_change", "dialect_translation"],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "device_remove", "generated", "tier_basic", "l1"],
            "difficulty": "L1",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated device-remove case.",
        },
        "generator": {
            "base_group": "001",
            "task_template": "device_remove",
            "strategy": "remove_device",
            "instruction_variant": variant_index,
        },
        "notes": "Generated device-remove case using a random removable device target.",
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

        removable = find_removable(block)
        if not removable:
            raise ValueError(f"No removable devices found in block {case_id}")
        selected = rng.choice(removable)
        expected_lines = [line for idx, line in enumerate(block) if idx != selected["line_index"]]
        variant_index = rng.randrange(len(DEVICE_REMOVE_RULE["instruction_templates"]))

        write_text(case_dir / "source.sp", block)
        write_text(case_dir / "expected.sp", expected_lines)

        case_json = build_case_json(case_id, case_dir, selected["device"], variant_index)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate randomized device_remove benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_device_remove", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
