#!/usr/bin/env python3

import argparse
import json
import random
import re
from pathlib import Path

try:
    from device_task_rules import DEVICE_ADD_RULES, choose_add_value, render_add_instruction, render_add_mos_instruction
except ModuleNotFoundError:  # pragma: no cover
    from scripts.device_task_rules import DEVICE_ADD_RULES, choose_add_value, render_add_instruction, render_add_mos_instruction


NODE_PATTERN = re.compile(r"^[A-Za-z_]\S*$")
DEVICE_NAME_PATTERN = re.compile(r"^([A-Za-z]+)(.+)$")

GND_LIKE = {"0", "gnd", "gnd!", "vss", "vss!"}
VDD_LIKE = {"vdd", "vdd!", "vcc", "vpwr", "vdd1", "vdd2"}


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


def collect_nodes(lines: list[str]) -> list[str]:
    nodes: list[str] = []
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix == "M" and len(tokens) >= 5:
            for node in tokens[1:5]:
                if node not in nodes:
                    nodes.append(node)
        elif prefix in {"R", "C", "L", "V", "I", "D"} and len(tokens) >= 3:
            for node in tokens[1:3]:
                if node not in nodes:
                    nodes.append(node)
    return [node for node in nodes if NODE_PATTERN.match(node) or node == "0"]

def choose_bulk_node(model: str, nodes: list[str], rng: random.Random) -> str | None:
    model_l = model.strip().lower()
    # Conventions: PMOS bulk -> VDD-like, NMOS bulk -> GND/0-like.
    if model_l == "pmos":
        candidates: list[str] = []
        for node in nodes:
            nl = node.lower()
            if nl in VDD_LIKE or nl.startswith("vdd"):
                candidates.append(node)
        # Do not invent new nodes; if no supply-like node exists, skip MOS add.
        return rng.choice(candidates) if candidates else None

    candidates = []
    for node in nodes:
        nl = node.lower()
        if nl in GND_LIKE or nl.startswith("gnd") or nl.startswith("vss"):
            candidates.append(node)
    if "0" not in candidates:
        candidates.append("0")
    return rng.choice(candidates) if candidates else "0"


def next_device_name(lines: list[str], prefix: str) -> str:
    existing = {line.split()[0].upper() for line in lines if line.strip() and not line.strip().startswith(("*", "."))}
    counter = 100
    while True:
        candidate = f"{prefix}{counter}".upper()
        if candidate not in existing:
            return candidate
        counter += 1


def render_new_device(rule: dict, lines: list[str], rng: random.Random) -> tuple[str, dict]:
    nodes = collect_nodes(lines)
    candidate_nodes = [node for node in nodes if node != "0"] or nodes
    if not candidate_nodes:
        raise ValueError("No usable nodes found for device_add case generation")
    device = next_device_name(lines, rule["prefix"])
    kind_prefix = {
        "resistor": "R",
        "capacitor": "C",
        "inductor": "L",
        "voltage_source": "V",
        "current_source": "I",
        "mos": "M",
    }[rule["device_kind"]]
    assert device.startswith(kind_prefix)

    if rule["device_kind"] == "mos":
        available = candidate_nodes if candidate_nodes else ["0"]
        model = rng.choice(rule["model_candidates"])
        bulk = choose_bulk_node(model, nodes, rng)
        if bulk is None:
            raise ValueError("No suitable bulk node for PMOS device_add")
        picked = [rng.choice(available) for _ in range(3)] + [bulk]
        w = rng.choice(rule["width_candidates"])
        l = rng.choice(rule["length_candidates"])
        new_line = f"{device} {picked[0]} {picked[1]} {picked[2]} {picked[3]} {model} w={w} l={l}"
        return new_line, {
            "device": device,
            "kind": rule["device_kind"],
            "nodes": picked,
            "model": model,
            "params": {"w": w, "l": l},
        }

    n1 = rng.choice(candidate_nodes)
    n2 = rng.choice(nodes if nodes else ["0"])
    if n1 == n2:
        n2 = "0" if n1 != "0" else candidate_nodes[0]
    value = choose_add_value(rule, rng)
    if rule["device_kind"] in {"voltage_source", "current_source"}:
        new_line = f"{device} {n1} {n2} DC {value}"
    else:
        new_line = f"{device} {n1} {n2} {value}"
    return new_line, {
        "device": device,
        "kind": rule["device_kind"],
        "nodes": [n1, n2],
        "value": value,
    }


def insert_before_end(lines: list[str], new_line: str) -> list[str]:
    updated = list(lines)
    for idx, line in enumerate(updated):
        if line.strip().lower() == ".end":
            updated.insert(idx, new_line)
            return updated
    updated.append(new_line)
    return updated


def build_case_json(case_id: str, case_dir: Path, add_info: dict, variant_index: int, rule_id: str) -> dict:
    rule = DEVICE_ADD_RULES[[r["rule_id"] for r in DEVICE_ADD_RULES].index(rule_id)]
    if add_info["kind"] == "mos":
        instruction = render_add_mos_instruction(
            rule,
            add_info["device"],
            add_info["nodes"][0],
            add_info["nodes"][1],
            add_info["nodes"][2],
            add_info["nodes"][3],
            add_info["model"],
            add_info["params"]["w"],
            add_info["params"]["l"],
            variant_index,
        )
        structured_target = {
            "kind": "device_add",
            "device": add_info["device"],
            "device_type": add_info["kind"],
            "nodes": add_info["nodes"],
            "model": add_info["model"],
            "params": add_info["params"],
        }
    else:
        instruction = render_add_instruction(rule, add_info["device"], add_info["nodes"][0], add_info["nodes"][1], add_info["value"], variant_index)
        structured_target = {
            "kind": "device_add",
            "device": add_info["device"],
            "device_type": add_info["kind"],
            "nodes": add_info["nodes"],
            "value": add_info["value"],
        }
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_device_add",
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
            "structured_targets": [structured_target],
        },
        "editable_region": {
            "mode": "entire_artifact",
            "description": "One new device statement may be inserted before .end.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_existing_statements"}],
            "description": "All pre-existing statements must remain unchanged.",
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
            "tags": ["spice", "device_add", "generated", "tier_basic", "l1", rule_id],
            "difficulty": "L1",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated device-add case.",
        },
        "generator": {
            "base_group": "001",
            "task_template": "device_add",
            "strategy": rule_id,
            "instruction_variant": variant_index,
        },
        "notes": f"Generated device-add case using rule {rule_id}.",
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

        last_error: Exception | None = None
        for _attempt in range(25):
            rule = rng.choice(DEVICE_ADD_RULES)
            try:
                new_line, add_info = render_new_device(rule, block, rng)
                break
            except Exception as exc:
                last_error = exc
        else:
            assert last_error is not None
            raise ValueError(f"Could not generate a valid device_add case for block {case_id}: {last_error}") from last_error

        expected_lines = insert_before_end(block, new_line)
        variant_index = rng.randrange(len(rule["instruction_templates"]))

        write_text(case_dir / "source.sp", block)
        write_text(case_dir / "expected.sp", expected_lines)

        case_json = build_case_json(case_id, case_dir, add_info, variant_index, rule["rule_id"])
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate randomized device_add benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_device_add", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
