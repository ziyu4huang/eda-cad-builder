#!/usr/bin/env python3

import argparse
import json
import random
import re
from pathlib import Path

try:
    from parameter_edit_rules import PARAMETER_EDIT_RULES, RULE_BY_ID, choose_new_value, render_instruction, is_candidate_allowed
    from eval_ir_match import spice_lines_are_noop
except ModuleNotFoundError:  # pragma: no cover - import fallback for package-style use
    from scripts.parameter_edit_rules import PARAMETER_EDIT_RULES, RULE_BY_ID, choose_new_value, render_instruction, is_candidate_allowed
    from scripts.eval_ir_match import spice_lines_are_noop


DEVICE_KIND_PATTERNS = {
    "mos": re.compile(r"^(M\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)(.*)$", re.IGNORECASE),
    "resistor": re.compile(r"^(R\S+)\s+(\S+)\s+(\S+)\s+([^\s]+)\s*$", re.IGNORECASE),
    "capacitor": re.compile(r"^(C\S+)\s+(\S+)\s+(\S+)\s+([^\s]+)\s*$", re.IGNORECASE),
    "voltage_source": re.compile(r"^(V\S+)\s+(\S+)\s+(\S+)\s+([^\s]+)\s*$", re.IGNORECASE),
    "current_source": re.compile(r"^(I\S+)\s+(\S+)\s+(\S+)\s+([^\s]+)\s*$", re.IGNORECASE),
}

def normalize_mos_wl_uppercase(lines: list[str]) -> list[str]:
    out: list[str] = []
    for line in lines:
        match = DEVICE_KIND_PATTERNS["mos"].match(line.strip())
        if not match:
            out.append(line)
            continue
        # Normalize W/L parameter keys to uppercase for readability and
        # style-consistency in prompts and expected artifacts.
        normalized = re.sub(r"\bw\s*=", "W=", line, flags=re.IGNORECASE)
        normalized = re.sub(r"\bl\s*=", "L=", normalized, flags=re.IGNORECASE)
        out.append(normalized)
    return out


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


def find_candidates(lines: list[str]) -> list[dict]:
    candidates: list[dict] = []
    for idx, line in enumerate(lines):
        stripped = line.strip()
        if not stripped or stripped.startswith("*") or stripped.startswith("."):
            continue

        for rule in PARAMETER_EDIT_RULES:
            if rule["device_kind"] == "mos":
                match = DEVICE_KIND_PATTERNS["mos"].match(stripped)
                if not match:
                    continue
                suffix = match.group(7)
                field_pattern = re.compile(rf"\b{rule['field']}\s*=\s*([^\s]+)", re.IGNORECASE)
                field_match = field_pattern.search(suffix)
                if not field_match:
                    continue
                candidates.append(
                    {
                        "rule_id": rule["rule_id"],
                        "line_index": idx,
                        "device": match.group(1),
                        "old_value": field_match.group(1),
                    }
                )
            elif rule["device_kind"] in {"resistor", "capacitor", "voltage_source", "current_source"}:
                match = DEVICE_KIND_PATTERNS[rule["device_kind"]].match(stripped)
                if not match:
                    continue
                if not is_candidate_allowed(rule, match.group(1)):
                    continue
                candidates.append(
                    {
                        "rule_id": rule["rule_id"],
                        "line_index": idx,
                        "device": match.group(1),
                        "old_value": match.group(4),
                    }
                )
    return candidates


def apply_rule(lines: list[str], candidate: dict, rng: random.Random) -> tuple[list[str], dict]:
    rule = RULE_BY_ID[candidate["rule_id"]]
    updated = list(lines)
    line = lines[candidate["line_index"]]
    new_value = choose_new_value(rule, candidate["old_value"], rng)
    instruction_variant = rng.randrange(len(rule["instruction_templates"]))

    if rule["device_kind"] == "mos":
        pattern = re.compile(rf"\b{rule['field']}\s*=\s*([^\s]+)", re.IGNORECASE)
        updated[candidate["line_index"]] = pattern.sub(f"{rule['field']}={new_value}", line, count=1)
    else:
        tokens = line.split()
        tokens[-1] = new_value
        updated[candidate["line_index"]] = " ".join(tokens)

    edit_info = {
        "device": candidate["device"],
        "field": rule["field"],
        "rule_id": rule["rule_id"],
        "instruction_variant": instruction_variant,
        "old_value": candidate["old_value"],
        "new_value": new_value,
    }
    return updated, edit_info


def build_case_json(case_id: str, case_dir: Path, edit_info: dict) -> dict:
    rule = RULE_BY_ID[edit_info["rule_id"]]
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_parameter_edit",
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
            "instruction": render_instruction(
                rule,
                edit_info["device"],
                edit_info["old_value"],
                edit_info["new_value"],
                edit_info["instruction_variant"],
            ),
            "dialect": "spice",
            "structured_targets": [
                {
                    "kind": "device_param_edit",
                    "device": edit_info["device"],
                    "param": edit_info["field"],
                    "old_value": edit_info["old_value"],
                    "new_value": edit_info["new_value"],
                }
            ],
        },
        "editable_region": {
            "mode": "instance_ids",
            "selectors": [edit_info["device"]],
            "description": f"Only the parameter list or scalar value of {edit_info['device']} may be changed.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [
                {
                    "scope": "all_except_instance_params",
                    "instance_ids": [edit_info["device"]],
                }
            ],
            "description": "All non-target statements must remain unchanged.",
        },
        "oracle_ref": {
            "id": "oracle.ir_match",
            "version": "0.1.0",
        },
        "constraints": {
            "normalization_policy": "spice_ir_v0",
            "required_checks": ["ir_match"],
            "forbidden_transforms": [
                "device_rename",
                "statement_reorder_with_semantic_change",
                "dialect_translation",
            ],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "parameter_edit", "generated", "tier_basic", "l1", edit_info["rule_id"]],
            "difficulty": "L1",
            "owner": "benchmark-core",
            "release_notes": "Auto-generated parameter-edit case.",
        },
        "generator": {
            "base_group": "001",
            "task_template": "parameter_edit",
            "strategy": edit_info["rule_id"],
            "instruction_variant": edit_info["instruction_variant"],
        },
        "notes": f"Generated parameter-edit case using rule {edit_info['rule_id']}.",
    }


def write_text(path: Path, lines: list[str]) -> None:
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def generate(input_path: Path, output_root: Path, seed: int) -> list[Path]:
    rng = random.Random(seed)
    blocks = split_blocks(input_path.read_text(encoding="utf-8"))
    created: list[Path] = []
    NOOP_RETRY_LIMIT = 8
    for index, block in enumerate(blocks, start=1):
        case_id = parse_case_id(block, index)
        case_dir = output_root / case_id

        candidates = find_candidates(block)
        if not candidates:
            raise ValueError(f"No editable parameter targets found in block {case_id}")

        # Primary draw uses the main rng so non-no-op blocks stay byte-stable
        # across reruns at the same seed.
        selected = rng.choice(candidates)
        expected_lines, edit_info = apply_rule(block, selected, rng)
        normalized_source = normalize_mos_wl_uppercase(block)
        normalized_expected = normalize_mos_wl_uppercase(expected_lines)

        # If the primary draw normalises to a no-op, retry with a side rng
        # so subsequent blocks still see the same main-rng state.
        if spice_lines_are_noop(normalized_source, normalized_expected):
            side_rng = random.Random(f"noop-retry:{seed}:{index}")
            recovered = False
            for _ in range(NOOP_RETRY_LIMIT):
                alt_selected = side_rng.choice(candidates)
                alt_expected_lines, alt_edit_info = apply_rule(block, alt_selected, side_rng)
                alt_normalized_expected = normalize_mos_wl_uppercase(alt_expected_lines)
                if not spice_lines_are_noop(normalized_source, alt_normalized_expected):
                    expected_lines = alt_expected_lines
                    edit_info = alt_edit_info
                    normalized_expected = alt_normalized_expected
                    recovered = True
                    break
            if not recovered:
                print(f"  [skip] {case_id}: {NOOP_RETRY_LIMIT} retries all no-op, skipping block", flush=True)
                continue

        # Only create the case dir after we know we'll write content.
        case_dir.mkdir(parents=True, exist_ok=True)
        write_text(case_dir / "source.sp", normalized_source)
        write_text(case_dir / "expected.sp", normalized_expected)

        case_json = build_case_json(case_id, case_dir, edit_info)
        (case_dir / "case.json").write_text(json.dumps(case_json, indent=2) + "\n", encoding="utf-8")
        created.append(case_dir)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate randomized parameter_edit benchmark cases from a multi-block SPICE file.")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_parameter_edit", help="Directory for generated case folders")
    parser.add_argument("--seed", type=int, default=0, help="Random seed for reproducible generation")
    args = parser.parse_args()

    created = generate(Path(args.input), Path(args.output_root), args.seed)
    print(json.dumps({"seed": args.seed, "generated_cases": [str(path) for path in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
