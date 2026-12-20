#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path

try:
    from device_replace_rules import (
        EXCLUDED_DEVICE_NAMES,
        MOS_REPLACEMENT_RULE,
        TWO_TERMINAL_REPLACEMENT_RULES,
        choose_mos_payload,
        choose_value,
        render_mos_instruction,
        render_two_terminal_instruction,
    )
except ModuleNotFoundError:  # pragma: no cover
    from scripts.device_replace_rules import (
        EXCLUDED_DEVICE_NAMES,
        MOS_REPLACEMENT_RULE,
        TWO_TERMINAL_REPLACEMENT_RULES,
        choose_mos_payload,
        choose_value,
        render_mos_instruction,
        render_two_terminal_instruction,
    )


SUPPORTED_TWO_TERMINAL_PREFIXES = {"R", "C", "L", "V", "I"}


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


def next_device_name(lines: list[str], prefix: str) -> str:
    existing = {line.split()[0].upper() for line in lines if line.strip() and not line.strip().startswith(("*", "."))}
    counter = 100
    while True:
        candidate = f"{prefix}{counter}".upper()
        if candidate not in existing:
            return candidate
        counter += 1



def find_replaceable(lines: list[str]) -> list[dict]:
    replaceable: list[dict] = []
    for line_index, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        device = tokens[0]
        prefix = device[0].upper()
        if device.upper() in EXCLUDED_DEVICE_NAMES:
            continue
        if prefix == "M" and len(tokens) >= 6:
            replaceable.append(
                {
                    "line_index": line_index,
                    "device": device,
                    "kind": "mos",
                    "nodes": tokens[1:5],
                }
            )
        elif prefix in SUPPORTED_TWO_TERMINAL_PREFIXES and len(tokens) == 4:
            replaceable.append(
                {
                    "line_index": line_index,
                    "device": device,
                    "kind": "two_terminal",
                    "nodes": tokens[1:3],
                    "old_kind_prefix": prefix,
                }
            )
    return replaceable


def replace_line(lines: list[str], line_index: int, new_line: str) -> list[str]:
    updated = list(lines)
    updated[line_index] = new_line
    return updated


def build_case_json(case_id: str, case_dir: Path, target: dict, replacement: dict, variant_index: int) -> dict:
    if replacement["kind"] == "mos":
        instruction = render_mos_instruction(
            target["device"],
            replacement["device"],
            replacement["nodes"][0],
            replacement["nodes"][1],
            replacement["nodes"][2],
            replacement["nodes"][3],
            replacement["model"],
            replacement["params"]["w"],
            replacement["params"]["l"],
            variant_index,
        )
        new_target = {
            "kind": "device_add",
            "device": replacement["device"],
            "device_type": "mos",
            "nodes": replacement["nodes"],
            "model": replacement["model"],
            "params": replacement["params"],
        }
        strategy = MOS_REPLACEMENT_RULE["rule_id"]
    else:
        rule = replacement["rule"]
        instruction = render_two_terminal_instruction(
            rule,
            target["device"],
            replacement["device"],
            replacement["nodes"][0],
            replacement["nodes"][1],
            replacement["value"],
            variant_index,
        )
        new_target = {
            "kind": "device_add",
            "device": replacement["device"],
            "device_type": replacement["kind"],
            "nodes": replacement["nodes"],
            "value": replacement["value"],
        }
        strategy = rule["rule_id"]

    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_device_replace",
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
                {"kind": "device_remove", "device": target["device"]},
                new_target,
            ],
        },
        "editable_region": {
            "mode": "custom",
            "selectors": [
                {"scope": "instance_ids", "instance_ids": [target["device"]]},
                {"scope": "new_statement"},
            ],
            "description": "One existing device may be replaced by one new device on the same nodes.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_except_replaced_statement"}],
            "description": "All non-target statements must remain unchanged.",
        },
        "oracle_ref": {"id": "oracle.ir_match", "version": "0.1.0"},
        "constraints": {
            "normalization_policy": "spice_ir_v0",
            "required_checks": ["ir_match"],
            "forbidden_transforms": ["device_rename", "statement_reorder_with_semantic_change", "dialect_translation"],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "device_replace", "generated", "tier_basic", "l1", strategy],
            "difficulty": "L1",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated device-replace case.",
        },
        "generator": {
            "base_group": "001",
            "task_template": "device_replace",
            "strategy": strategy,
            "instruction_variant": variant_index,
        },
        "notes": f"Generated device-replace case replacing {target['device']} with {replacement['device']}.",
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

        replaceable = find_replaceable(block)
        if not replaceable:
            raise ValueError(f"No replaceable devices found in block {case_id}")
        target = rng.choice(replaceable)

        if target["kind"] == "mos":
            payload = choose_mos_payload(rng)
            new_device = next_device_name(block, MOS_REPLACEMENT_RULE["prefix"])
            new_line = f"{new_device} {target['nodes'][0]} {target['nodes'][1]} {target['nodes'][2]} {target['nodes'][3]} {payload['model']} w={payload['w']} l={payload['l']}"
            replacement = {
                "kind": "mos",
                "device": new_device,
                "nodes": target["nodes"],
                "model": payload["model"],
                "params": {"w": payload["w"], "l": payload["l"]},
            }
            variant_index = rng.randrange(len(MOS_REPLACEMENT_RULE["instruction_templates"]))
        else:
            # Allow both cross-kind replacement and same-kind replacement variants.
            # Same-kind replacement is still a statement replacement (new device id and new value).
            candidate_rules = list(TWO_TERMINAL_REPLACEMENT_RULES)
            rule = rng.choice(candidate_rules)
            value = choose_value(rule, rng)
            new_device = next_device_name(block, rule["prefix"])
            new_line = f"{new_device} {target['nodes'][0]} {target['nodes'][1]} {value}"
            replacement = {
                "kind": rule["device_kind"],
                "device": new_device,
                "nodes": target["nodes"],
                "value": value,
                "rule": rule,
            }
            variant_index = rng.randrange(len(rule["instruction_templates"]))

        expected_lines = replace_line(block, target["line_index"], new_line)

        write_text(case_dir / "source.sp", block)
        write_text(case_dir / "expected.sp", expected_lines)
        case_json = build_case_json(case_id, case_dir, target, replacement, variant_index)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate randomized device_replace benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_device_replace", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
