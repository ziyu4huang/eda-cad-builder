#!/usr/bin/env python3

import argparse
import json
import random
from pathlib import Path

try:
    from connectivity_task_rules import (
        CONNECTIVITY_EDIT_RULES,
        EXCLUDED_DEVICE_NAMES,
        render_connectivity_instruction,
    )
    from eval_ir_match import spice_lines_are_noop
except ModuleNotFoundError:  # pragma: no cover
    from scripts.connectivity_task_rules import (
        CONNECTIVITY_EDIT_RULES,
        EXCLUDED_DEVICE_NAMES,
        render_connectivity_instruction,
    )
    from scripts.eval_ir_match import spice_lines_are_noop


ROLE_INDEX_BY_PREFIX = {
    "M": {"drain": 1, "gate": 2, "source": 3, "bulk": 4},
    "R": {"terminal_1": 1, "terminal_2": 2},
    "C": {"terminal_1": 1, "terminal_2": 2},
    "L": {"terminal_1": 1, "terminal_2": 2},
    "V": {"terminal_1": 1, "terminal_2": 2},
    "I": {"terminal_1": 1, "terminal_2": 2},
}

KIND_BY_TWO_TERMINAL_PREFIX = {
    "R": "resistor",
    "C": "capacitor",
    "L": "inductor",
    "V": "voltage_source",
    "I": "current_source",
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


def existing_nodes(lines: list[str]) -> set[str]:
    nodes: set[str] = {"0"}
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if prefix == "M" and len(tokens) >= 5:
            nodes.update(tokens[1:5])
        elif prefix in {"R", "C", "L", "V", "I", "D"} and len(tokens) >= 3:
            nodes.update(tokens[1:3])
    return nodes


def next_new_node(nodes: set[str], rng: random.Random) -> str:
    # Random-but-reproducible node name to reduce "rigid" patterns.
    existing = {n.lower() for n in nodes}
    for _ in range(1000):
        candidate = f"ctrl_{rng.getrandbits(24):06x}"
        if candidate.lower() not in existing:
            return candidate
    # Fallback to deterministic sequential naming.
    counter = 1
    while True:
        candidate = f"ctrl_{counter:03d}"
        if candidate.lower() not in existing:
            return candidate
        counter += 1


def choose_reconnect_target_node(nodes: set[str], old_node: str, rng: random.Random, forbidden_nodes: set[str] | None = None) -> str:
    # Prefer reconnecting to an existing node (more "industrial" edits) while keeping
    # deterministic sampling. Fall back to a fresh node if needed.
    forbidden_l = {n.strip().lower() for n in (forbidden_nodes or set()) if n.strip()}
    forbidden_l.add(old_node.strip().lower())
    eligible_existing = sorted(
        n for n in nodes
        if n.strip() and n.lower() not in forbidden_l
    )
    eligible_existing = [n for n in eligible_existing if n.lower() not in {"gnd"}]
    if eligible_existing and rng.random() < 0.7:
        # Avoid overusing ground; allow "0" sometimes.
        non_zero = [n for n in eligible_existing if n != "0"]
        pool = non_zero if non_zero and rng.random() < 0.85 else eligible_existing
        return rng.choice(pool)
    return next_new_node(nodes, rng)


def collect_candidates(lines: list[str]) -> list[dict]:
    candidates: list[dict] = []
    # Allow rule library to expand without hardcoding just two rule_ids.
    mos_rules = [r for r in CONNECTIVITY_EDIT_RULES if r["device_kind"] == "mos"]
    two_terminal_rules = [r for r in CONNECTIVITY_EDIT_RULES if r["device_kind"] == "two_terminal"]
    for line_index, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue
        tokens = stripped.split()
        prefix = tokens[0][0].upper()
        if tokens[0].upper() in EXCLUDED_DEVICE_NAMES:
            continue
        if prefix == "M" and len(tokens) >= 6:
            device = tokens[0]
            for rule in mos_rules:
                for role in rule["roles"]:
                    token_index = ROLE_INDEX_BY_PREFIX["M"][role]
                    old_node = tokens[token_index]
                    candidates.append(
                        {
                            "rule_id": rule["rule_id"],
                            "line_index": line_index,
                            "device": device,
                            "role": role,
                            "old_node": old_node,
                        }
                    )
        elif prefix in {"R", "C", "L", "V", "I"} and len(tokens) >= 4:
            device = tokens[0]
            actual_kind = KIND_BY_TWO_TERMINAL_PREFIX[prefix]
            terminal_nodes = tokens[1:3]
            if terminal_nodes[0].lower() == terminal_nodes[1].lower():
                continue
            for rule in two_terminal_rules:
                applies_to = rule.get("applies_to_kinds")
                if applies_to is not None and actual_kind not in applies_to:
                    continue
                for role in rule["roles"]:
                    token_index = ROLE_INDEX_BY_PREFIX[prefix][role]
                    old_node = tokens[token_index]
                    if terminal_nodes.count(old_node) != 1:
                        continue
                    other_node = terminal_nodes[1] if token_index == 1 else terminal_nodes[0]
                    candidates.append(
                        {
                            "rule_id": rule["rule_id"],
                            "line_index": line_index,
                            "device": device,
                            "role": role,
                            "old_node": old_node,
                            "forbidden_new_nodes": [old_node, other_node],
                        }
                    )
    return candidates


def apply_reconnect(lines: list[str], candidate: dict, new_node: str) -> list[str]:
    updated = list(lines)
    tokens = updated[candidate["line_index"]].split()
    prefix = tokens[0][0].upper()
    token_index = ROLE_INDEX_BY_PREFIX[prefix][candidate["role"]]
    tokens[token_index] = new_node
    updated[candidate["line_index"]] = " ".join(tokens)
    return updated


def build_instruction(rule: dict, candidate: dict, new_node: str, variant_index: int) -> str:
    return render_connectivity_instruction(rule, candidate["device"], candidate["role"], candidate["old_node"], new_node, variant_index)


def build_case_json(case_id: str, case_dir: Path, candidate: dict, new_node: str, variant_index: int) -> dict:
    rule = next(rule for rule in CONNECTIVITY_EDIT_RULES if rule["rule_id"] == candidate["rule_id"])
    structured_targets = [
        {
            "kind": "device_pin_reconnect",
            "device": candidate["device"],
            "pin_role": candidate["role"],
            "old_node": candidate["old_node"],
            "new_node": new_node,
        }
    ]
    selectors = [
        {
            "scope": "instance_pin",
            "instance_id": candidate["device"],
            "pin_role": candidate["role"],
        }
    ]
    difficulty = "L1"

    instruction = build_instruction(rule, candidate, new_node, variant_index)
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_connectivity_edit",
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
            "selectors": selectors,
            "description": "One existing device terminal connection may change.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_except_target_pin"}],
            "description": "All non-target connections and existing statements must be preserved.",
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
            "tags": ["spice", "connectivity_edit", "generated", "tier_basic", difficulty.lower(), candidate["rule_id"]],
            "difficulty": difficulty,
            "owner": "benchmark-core",
            "release_notes": "Auto-generated connectivity-edit case.",
        },
        "generator": {
            "base_group": "001",
            "task_template": "connectivity_edit",
            "strategy": candidate["rule_id"],
            "instruction_variant": variant_index,
        },
        "notes": f"Generated connectivity-edit case using rule {candidate['rule_id']}.",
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

        candidates = collect_candidates(block)
        if not candidates:
            raise ValueError(f"No connectivity-edit candidates found for {case_id}")
        candidate = rng.choice(candidates)
        nodes = existing_nodes(block)
        new_node = choose_reconnect_target_node(nodes, candidate["old_node"], rng, set(candidate.get("forbidden_new_nodes", [])))
        expected_lines = apply_reconnect(block, candidate, new_node)

        rule = next(rule for rule in CONNECTIVITY_EDIT_RULES if rule["rule_id"] == candidate["rule_id"])
        variant_index = rng.randrange(len(rule["instruction_templates"]))

        if spice_lines_are_noop(block, expected_lines):
            print(f"  [skip] {case_id}: connectivity edit normalises to no-op, skipping block", flush=True)
            continue
        write_text(case_dir / "source.sp", block)
        write_text(case_dir / "expected.sp", expected_lines)
        case_json = build_case_json(case_id, case_dir, candidate, new_node, variant_index)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate randomized connectivity_edit benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_connectivity_edit", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
