#!/usr/bin/env python3

from __future__ import annotations

import argparse
import json
import random
import sys
from pathlib import Path

_SCRIPT_DIR = Path(__file__).resolve().parent
if str(_SCRIPT_DIR) not in sys.path:
    # Ensure sibling imports resolve to NETBench_0409/scripts first.
    sys.path.insert(0, str(_SCRIPT_DIR))

try:
    from generate_parameter_edit_cases import find_candidates as find_param_candidates
    from generate_parameter_edit_cases import apply_rule as apply_param_rule
    from parameter_edit_rules import RULE_BY_ID as PARAM_RULE_BY_ID
    from parameter_edit_rules import render_instruction as render_param_instruction
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_parameter_edit_cases import find_candidates as find_param_candidates
    from scripts.generate_parameter_edit_cases import apply_rule as apply_param_rule
    from scripts.parameter_edit_rules import RULE_BY_ID as PARAM_RULE_BY_ID
    from scripts.parameter_edit_rules import render_instruction as render_param_instruction

try:
    from generate_device_add_cases import render_new_device as render_add_device
    from generate_device_add_cases import insert_before_end as insert_before_end
    from device_task_rules import DEVICE_ADD_RULES
    from device_task_rules import render_add_instruction, render_add_mos_instruction
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_device_add_cases import render_new_device as render_add_device
    from scripts.generate_device_add_cases import insert_before_end as insert_before_end
    from scripts.device_task_rules import DEVICE_ADD_RULES
    from scripts.device_task_rules import render_add_instruction, render_add_mos_instruction

try:
    from generate_device_remove_cases import find_removable as find_removable
    from device_task_rules import DEVICE_REMOVE_RULE, render_remove_instruction
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_device_remove_cases import find_removable as find_removable
    from scripts.device_task_rules import DEVICE_REMOVE_RULE, render_remove_instruction

try:
    from generate_connectivity_edit_cases import collect_candidates as collect_connectivity_candidates
    from generate_connectivity_edit_cases import existing_nodes as existing_connectivity_nodes
    from generate_connectivity_edit_cases import choose_reconnect_target_node as choose_reconnect_target_node
    from generate_connectivity_edit_cases import apply_reconnect as apply_reconnect
    from connectivity_task_rules import CONNECTIVITY_EDIT_RULES, render_connectivity_instruction
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_connectivity_edit_cases import collect_candidates as collect_connectivity_candidates
    from scripts.generate_connectivity_edit_cases import existing_nodes as existing_connectivity_nodes
    from scripts.generate_connectivity_edit_cases import choose_reconnect_target_node as choose_reconnect_target_node
    from scripts.generate_connectivity_edit_cases import apply_reconnect as apply_reconnect
    from scripts.connectivity_task_rules import CONNECTIVITY_EDIT_RULES, render_connectivity_instruction

try:
    from generate_device_replace_cases import find_replaceable as find_replaceable
    from generate_device_replace_cases import replace_line as replace_line
    from generate_device_replace_cases import next_device_name as next_device_name_random
    from device_replace_rules import (
        MOS_REPLACEMENT_RULE,
        TWO_TERMINAL_REPLACEMENT_RULES,
        choose_mos_payload,
        choose_value,
        render_mos_instruction,
        render_two_terminal_instruction,
    )
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_device_replace_cases import find_replaceable as find_replaceable
    from scripts.generate_device_replace_cases import replace_line as replace_line
    from scripts.generate_device_replace_cases import next_device_name as next_device_name_random
    from scripts.device_replace_rules import (
        MOS_REPLACEMENT_RULE,
        TWO_TERMINAL_REPLACEMENT_RULES,
        choose_mos_payload,
        choose_value,
        render_mos_instruction,
        render_two_terminal_instruction,
    )

try:
    from generate_rename_propagation_cases import collect_node_usage as collect_node_usage
    from generate_rename_propagation_cases import next_new_node as next_rename_node
    from generate_rename_propagation_cases import apply_node_rename as apply_node_rename
    from generate_rename_propagation_cases import INSTRUCTION_TEMPLATES as RENAME_INSTRUCTION_TEMPLATES
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_rename_propagation_cases import collect_node_usage as collect_node_usage
    from scripts.generate_rename_propagation_cases import next_new_node as next_rename_node
    from scripts.generate_rename_propagation_cases import apply_node_rename as apply_node_rename
    from scripts.generate_rename_propagation_cases import INSTRUCTION_TEMPLATES as RENAME_INSTRUCTION_TEMPLATES

try:
    from generate_subckt_edit_cases import find_subckt_candidates as find_subckt_rename_candidates
    from generate_subckt_edit_cases import rename_subckt as rename_subckt
    from generate_subckt_edit_cases import INSTRUCTION_TEMPLATES as SUBCKT_RENAME_TEMPLATES
except ModuleNotFoundError:  # pragma: no cover  # legacy subckt-rename steps not part of netbench_v2
    find_subckt_rename_candidates = rename_subckt = SUBCKT_RENAME_TEMPLATES = None

try:
    from generate_subckt_port_swap_cases import find_subckt_candidates as find_subckt_port_swap_candidates
    from generate_subckt_port_swap_cases import pick_new_subckt_name as pick_new_subckt_name
    from generate_subckt_port_swap_cases import rename_subckt as rename_subckt_interface
    from generate_subckt_port_swap_cases import swap_ports as swap_subckt_ports
    from generate_subckt_port_swap_cases import INSTRUCTION_TEMPLATES as SUBCKT_INTERFACE_TEMPLATES
except ModuleNotFoundError:  # pragma: no cover
    from scripts.generate_subckt_port_swap_cases import find_subckt_candidates as find_subckt_port_swap_candidates
    from scripts.generate_subckt_port_swap_cases import pick_new_subckt_name as pick_new_subckt_name
    from scripts.generate_subckt_port_swap_cases import rename_subckt as rename_subckt_interface
    from scripts.generate_subckt_port_swap_cases import swap_ports as swap_subckt_ports
    from scripts.generate_subckt_port_swap_cases import INSTRUCTION_TEMPLATES as SUBCKT_INTERFACE_TEMPLATES

try:
    from generate_subckt_port_add_cases import find_subckt_candidates as find_subckt_port_add_candidates
    from generate_subckt_port_add_cases import pick_new_port as pick_subckt_new_port_rng
    from generate_subckt_port_add_cases import pick_new_node as pick_subckt_new_node_rng
    from generate_subckt_port_add_cases import insert_subckt_port as insert_subckt_port_rng
    from generate_subckt_port_add_cases import INSTRUCTION_TEMPLATES as SUBCKT_PORT_ADD_TEMPLATES
except ModuleNotFoundError:  # pragma: no cover  # legacy subckt port-add steps not part of netbench_v2
    find_subckt_port_add_candidates = pick_subckt_new_port_rng = pick_subckt_new_node_rng = insert_subckt_port_rng = SUBCKT_PORT_ADD_TEMPLATES = None

# legacy subckt port-delete steps not part of netbench_v2
find_subckt_port_delete_candidates = delete_subckt_port = SUBCKT_PORT_DELETE_TEMPLATES = None
try:
    from eval_ir_match import spice_lines_are_noop
except ModuleNotFoundError:  # pragma: no cover
    from scripts.eval_ir_match import spice_lines_are_noop


FAMILY = "netlist_basic_compound_edit_sequence"

# Only families whose step kinds are fully covered by _compound_step_satisfied.
# subckt_edit / subckt_port_swap / subckt_port_add / subckt_port_delete are
# excluded until their oracle handlers are implemented.
DEFAULT_STEP_LIBRARY = (
    "parameter_edit",
    "device_add",
    "device_remove",
    "connectivity_edit",
    "device_replace",
    "rename_propagation",
)

SUBCKT_INTERNAL_DEFAULT_STEP_LIBRARY = (
    "parameter_edit",
    "device_add",
    "device_remove",
    "connectivity_edit",
    "device_replace",
)

PROMPT_SUFFIXES = [
    "Output only the final rewritten netlist.",
    "Return only the resulting SPICE netlist (no explanation).",
    "Apply all steps in order and output only the final netlist.",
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


def write_text(path: Path, lines: list[str]) -> None:
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def _render_compound_instruction(step_instructions: list[str], suffix: str) -> str:
    parts: list[str] = []
    for idx, text in enumerate(step_instructions, start=1):
        parts.append(f"Step {idx}: {text.strip()}")
    return " ".join(parts) + f" {suffix}"


def _render_compound_instruction_with_scope(scope_text: str, step_instructions: list[str], suffix: str) -> str:
    parts: list[str] = [scope_text.strip()]
    for idx, text in enumerate(step_instructions, start=1):
        parts.append(f"Step {idx}: {text.strip()}")
    return " ".join(parts) + f" {suffix}"


def find_subckt_regions(lines: list[str]) -> list[dict]:
    regions: list[dict] = []
    current: dict | None = None
    for idx, line in enumerate(lines):
        lowered = line.strip().lower()
        if lowered.startswith(".subckt "):
            tokens = line.split()
            if len(tokens) < 2:
                continue
            current = {
                "name": tokens[1],
                "start_index": idx,
                "body_start_index": idx + 1,
                "body_end_index": None,
                "end_index": None,
            }
            continue
        if lowered.startswith(".ends") and current is not None:
            current["end_index"] = idx
            current["body_end_index"] = idx - 1
            regions.append(current)
            current = None
    return regions


def _apply_step_with_optional_scope(
    lines: list[str],
    step_fn,
    rng: random.Random,
    blocked_devices: set[str],
    subckt_scope: dict | None,
) -> tuple[list[str], list[dict], str, set[str]]:
    if subckt_scope is None:
        return step_fn(lines, rng, blocked_devices)
    body_start = subckt_scope["body_start_index"]
    body_end = subckt_scope["body_end_index"]
    if body_end is None or body_end < body_start:
        raise ValueError("Invalid subckt scope")
    body = list(lines[body_start : body_end + 1])
    updated_body, step_targets, step_text, touched = step_fn(body, rng, blocked_devices)
    updated = list(lines)
    updated[body_start : body_end + 1] = updated_body
    delta = len(updated_body) - (body_end - body_start + 1)
    if delta != 0:
        subckt_scope["body_end_index"] = body_end + delta
        subckt_scope["end_index"] = subckt_scope["end_index"] + delta
    return updated, step_targets, step_text, touched


def _apply_parameter_edit(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    candidates = [c for c in find_param_candidates(lines) if c.get("device") not in blocked_devices]
    if not candidates:
        raise ValueError("No parameter-edit candidates")
    selected = rng.choice(candidates)
    updated, edit_info = apply_param_rule(lines, selected, rng)
    rule = PARAM_RULE_BY_ID[edit_info["rule_id"]]
    instruction = render_param_instruction(
        rule,
        edit_info["device"],
        edit_info["old_value"],
        edit_info["new_value"],
        edit_info["instruction_variant"],
    )
    target = {
        "kind": "device_param_edit",
        "device": edit_info["device"],
        "param": edit_info["field"],
        "old_value": edit_info["old_value"],
        "new_value": edit_info["new_value"],
        "rule_id": edit_info["rule_id"],
    }
    return updated, [target], instruction, {edit_info["device"]}


def _apply_device_add(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    rule = rng.choice(DEVICE_ADD_RULES)
    new_line, add_info = render_add_device(rule, lines, rng)
    if add_info["device"] in blocked_devices:
        raise ValueError("Generated add device conflicts with blocked_devices")
    updated = insert_before_end(lines, new_line)
    variant_index = rng.randrange(len(rule["instruction_templates"]))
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
        target = {
            "kind": "device_add",
            "device": add_info["device"],
            "device_type": add_info["kind"],
            "nodes": add_info["nodes"],
            "model": add_info["model"],
            "params": add_info["params"],
            "rule_id": rule["rule_id"],
        }
    else:
        instruction = render_add_instruction(
            rule,
            add_info["device"],
            add_info["nodes"][0],
            add_info["nodes"][1],
            add_info["value"],
            variant_index,
        )
        target = {
            "kind": "device_add",
            "device": add_info["device"],
            "device_type": add_info["kind"],
            "nodes": add_info["nodes"],
            "value": add_info["value"],
            "rule_id": rule["rule_id"],
        }
    return updated, [target], instruction, {add_info["device"]}


def _apply_device_remove(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    removable = [r for r in find_removable(lines) if r.get("device") not in blocked_devices]
    if not removable:
        raise ValueError("No removable devices")
    selected = rng.choice(removable)
    updated = [line for idx, line in enumerate(lines) if idx != selected["line_index"]]
    variant_index = rng.randrange(len(DEVICE_REMOVE_RULE["instruction_templates"]))
    instruction = render_remove_instruction(selected["device"], variant_index)
    target = {"kind": "device_remove", "device": selected["device"]}
    return updated, [target], instruction, {selected["device"]}


def _apply_connectivity_edit(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    candidates = [c for c in collect_connectivity_candidates(lines) if c.get("device") not in blocked_devices]
    if not candidates:
        raise ValueError("No connectivity-edit candidates")
    candidate = rng.choice(candidates)
    rule = next(r for r in CONNECTIVITY_EDIT_RULES if r["rule_id"] == candidate["rule_id"])
    nodes = existing_connectivity_nodes(lines)
    new_node = choose_reconnect_target_node(nodes, candidate["old_node"], rng, set(candidate.get("forbidden_new_nodes", [])))
    updated = apply_reconnect(lines, candidate, new_node)
    variant_index = rng.randrange(len(rule["instruction_templates"]))
    instruction = render_connectivity_instruction(rule, candidate["device"], candidate["role"], candidate["old_node"], new_node, variant_index)
    target = {
        "kind": "device_pin_reconnect",
        "device": candidate["device"],
        "pin_role": candidate["role"],
        "old_node": candidate["old_node"],
        "new_node": new_node,
        "rule_id": candidate["rule_id"],
    }
    return updated, [target], instruction, {candidate["device"]}


def _apply_device_replace(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    replaceable = [c for c in find_replaceable(lines) if c.get("device") not in blocked_devices]
    if not replaceable:
        raise ValueError("No replaceable devices")
    target = rng.choice(replaceable)

    if target["kind"] == "mos":
        payload = choose_mos_payload(rng)
        new_device = next_device_name_random(lines, MOS_REPLACEMENT_RULE["prefix"])
        if new_device in blocked_devices:
            raise ValueError("Replacement device conflicts with blocked_devices")
        new_line = f"{new_device} {target['nodes'][0]} {target['nodes'][1]} {target['nodes'][2]} {target['nodes'][3]} {payload['model']} w={payload['w']} l={payload['l']}"
        updated = replace_line(lines, target["line_index"], new_line)
        variant_index = rng.randrange(len(MOS_REPLACEMENT_RULE["instruction_templates"]))
        instruction = render_mos_instruction(
            target["device"],
            new_device,
            target["nodes"][0],
            target["nodes"][1],
            target["nodes"][2],
            target["nodes"][3],
            payload["model"],
            payload["w"],
            payload["l"],
            variant_index,
        )
        targets = [
            {
                "kind": "device_replace",
                "old_device": target["device"],
                "new_device": new_device,
                "new_device_type": "mos",
                "nodes": target["nodes"],
                "model": payload["model"],
                "params": {"w": payload["w"], "l": payload["l"]},
                "rule_id": MOS_REPLACEMENT_RULE["rule_id"],
            }
        ]
        touched = {target["device"], new_device}
        return updated, targets, instruction, touched

    rule = rng.choice(list(TWO_TERMINAL_REPLACEMENT_RULES))
    value = choose_value(rule, rng)
    new_device = next_device_name_random(lines, rule["prefix"])
    if new_device in blocked_devices:
        raise ValueError("Replacement device conflicts with blocked_devices")
    new_line = f"{new_device} {target['nodes'][0]} {target['nodes'][1]} {value}"
    updated = replace_line(lines, target["line_index"], new_line)
    variant_index = rng.randrange(len(rule["instruction_templates"]))
    instruction = render_two_terminal_instruction(rule, target["device"], new_device, target["nodes"][0], target["nodes"][1], value, variant_index)
    targets = [
        {
            "kind": "device_replace",
            "old_device": target["device"],
            "new_device": new_device,
            "new_device_type": rule["device_kind"],
            "nodes": target["nodes"],
            "value": value,
            "rule_id": rule["rule_id"],
        }
    ]
    touched = {target["device"], new_device}
    return updated, targets, instruction, touched


def _apply_rename_propagation(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    usage = collect_node_usage(lines)
    candidates = [node for node, refs in usage.items() if node.lower() not in {"0", "gnd", "vdd"} and len(refs) >= 2]
    if not candidates:
        raise ValueError("No rename-propagation candidates")
    old_node = rng.choice(candidates)
    new_node = next_rename_node(usage, rng)
    updated, affected_devices = apply_node_rename(lines, old_node, new_node)
    # Block all affected devices so subsequent device-level steps cannot conflict.
    touched = set(affected_devices)
    if touched & blocked_devices:
        raise ValueError("rename_propagation touches blocked devices")
    variant_index = rng.randrange(len(RENAME_INSTRUCTION_TEMPLATES))
    instruction = RENAME_INSTRUCTION_TEMPLATES[variant_index].format(old_node=old_node, new_node=new_node)
    target = {
        "kind": "node_rename_propagation",
        "old_node": old_node,
        "new_node": new_node,
        "affected_devices": affected_devices,
    }
    return updated, [target], instruction, touched


def _apply_subckt_edit(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    candidates = find_subckt_rename_candidates(lines)
    if not candidates:
        raise ValueError("No subckt_edit candidates")
    selected = rng.choice(candidates)
    old_name = selected["subckt_name"]
    new_name = f"{old_name}_v2"
    updated = rename_subckt(lines, selected, new_name)
    variant_index = rng.randrange(len(SUBCKT_RENAME_TEMPLATES))
    instruction = SUBCKT_RENAME_TEMPLATES[variant_index].format(old_name=old_name, new_name=new_name)
    target = {"kind": "subckt_rename", "old_name": old_name, "new_name": new_name, "affected_instance_count": len(selected["instance_indices"])}
    return updated, [target], instruction, set()


def _apply_subckt_port_swap(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    candidates = find_subckt_port_swap_candidates(lines)
    if not candidates:
        raise ValueError("No subckt_port_swap candidates")
    selected = rng.choice(candidates)
    # Keep interface_edit disjoint from subckt_port_add: only rename or swap.
    possible = ["rename_subckt"]
    if len(selected.get("ports", [])) >= 2:
        possible.append("swap_ports")
    strategy = rng.choice(possible)

    if strategy == "rename_subckt":
        old_name = selected["subckt_name"]
        new_name = pick_new_subckt_name(selected.get("all_subckt_names", []), old_name, rng)
        updated = rename_subckt_interface(lines, selected, new_name)
        instruction = SUBCKT_INTERFACE_TEMPLATES[0].format(old_name=old_name, new_name=new_name, port_a="", port_b="", subckt_name=old_name)
        target = {
            "kind": "subckt_rename",
            "old_name": old_name,
            "new_name": new_name,
            "affected_instance_count": len(selected["instance_indices"]),
        }
        return updated, [target], instruction, set()

    subckt_name = selected["subckt_name"]
    ports = list(selected["ports"])
    idx_a, idx_b = rng.sample(range(len(ports)), 2)
    port_a, port_b = ports[idx_a], ports[idx_b]
    updated = swap_subckt_ports(lines, selected, port_a, port_b)
    instruction = SUBCKT_INTERFACE_TEMPLATES[1].format(subckt_name=subckt_name, port_a=port_a, port_b=port_b, old_name=subckt_name, new_name=subckt_name)
    target = {
        "kind": "subckt_port_swap",
        "subckt_name": subckt_name,
        "port_a": port_a,
        "port_b": port_b,
        "affected_instance_count": len(selected["instance_indices"]),
    }
    return updated, [target], instruction, set()


def _apply_subckt_port_add(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    candidates = find_subckt_port_add_candidates(lines)
    if not candidates:
        raise ValueError("No subckt_port_add candidates")
    selected = rng.choice(candidates)
    new_port = pick_subckt_new_port_rng(selected["ports"], rng)
    new_node = pick_subckt_new_node_rng(lines, rng)
    ports = list(selected["ports"])
    insert_pos = rng.randrange(len(ports) + 1)
    if insert_pos == 0:
        anchor_desc = "at the beginning"
    elif insert_pos == len(ports):
        anchor_desc = "at the end"
    else:
        anchor_desc = f"immediately after port {ports[insert_pos - 1]}"
    updated = insert_subckt_port_rng(lines, selected, new_port, new_node, insert_pos)
    variant_index = rng.randrange(len(SUBCKT_PORT_ADD_TEMPLATES))
    instruction = SUBCKT_PORT_ADD_TEMPLATES[variant_index].format(
        subckt_name=selected["subckt_name"],
        new_port=new_port,
        new_node=new_node,
        anchor_desc=anchor_desc,
    )
    target = {
        "kind": "subckt_port_add",
        "subckt_name": selected["subckt_name"],
        "new_port": new_port,
        "new_node": new_node,
        "insert_pos": insert_pos,
        "affected_instance_count": len(selected["instance_indices"]),
    }
    return updated, [target], instruction, set()


def _apply_subckt_port_delete(lines: list[str], rng: random.Random, blocked_devices: set[str]) -> tuple[list[str], list[dict], str, set[str]]:
    candidates = find_subckt_port_delete_candidates(lines)
    if not candidates:
        raise ValueError("No subckt_port_delete candidates")
    selected = rng.choice(candidates)
    ports = selected["ports"]
    deletable_positions = selected.get("deletable_positions", [])
    if not deletable_positions:
        raise ValueError("No deletable non-global subckt ports")
    delete_pos = rng.choice(deletable_positions)
    if delete_pos == 0:
        anchor_desc = "the first port"
    elif delete_pos == len(ports) - 1:
        anchor_desc = "the last port"
    else:
        anchor_desc = f"the port immediately after {ports[delete_pos - 1]}"
    updated, old_port, old_node = delete_subckt_port(lines, selected, delete_pos)
    variant_index = rng.randrange(len(SUBCKT_PORT_DELETE_TEMPLATES))
    instruction = SUBCKT_PORT_DELETE_TEMPLATES[variant_index].format(
        subckt_name=selected["subckt_name"],
        old_port=old_port,
        anchor_desc=anchor_desc,
    )
    target = {"kind": "subckt_port_delete", "subckt_name": selected["subckt_name"], "old_port": old_port, "old_node": old_node, "delete_pos": delete_pos, "affected_instance_count": len(selected["instance_indices"])}
    return updated, [target], instruction, set()


STEP_FN_BY_KIND = {
    "parameter_edit": _apply_parameter_edit,
    "device_add": _apply_device_add,
    "device_remove": _apply_device_remove,
    "connectivity_edit": _apply_connectivity_edit,
    "device_replace": _apply_device_replace,
    "rename_propagation": _apply_rename_propagation,
    "subckt_edit": _apply_subckt_edit,
    "subckt_port_swap": _apply_subckt_port_swap,
    "subckt_port_add": _apply_subckt_port_add,
    "subckt_port_delete": _apply_subckt_port_delete,
}


def _parse_csv(value: str) -> list[str]:
    return [part.strip() for part in value.split(",") if part.strip()]


def build_case_json(
    case_id: str,
    case_dir: Path,
    structured_targets: list[dict],
    step_instructions: list[str],
    prompt_suffix: str,
    generator_info: dict,
    instruction_override: str | None = None,
) -> dict:
    instruction = instruction_override or _render_compound_instruction(step_instructions, prompt_suffix)
    difficulty = "L3" if len(structured_targets) >= 6 else "L2"
    difficulty_tag = difficulty.lower()
    editable_selectors: list[dict] = []
    for target in structured_targets:
        kind = target.get("kind")
        if kind in {"device_param_edit", "device_add", "device_remove"}:
            device = target.get("device")
            if device:
                editable_selectors.append({"scope": "device", "name": device})
        elif kind == "device_replace":
            for key in ("old_device", "new_device"):
                device = target.get(key)
                if device:
                    editable_selectors.append({"scope": "device", "name": device})
        elif kind == "device_pin_reconnect":
            device = target.get("device")
            role = target.get("pin_role")
            if device and role:
                editable_selectors.append({"scope": "instance_pin", "instance_id": device, "pin_role": role})
        elif kind == "node_rename_propagation":
            old_node = target.get("old_node")
            if old_node:
                editable_selectors.append({"scope": "node_name", "node": old_node})
        elif kind == "subckt_rename":
            old_name = target.get("old_name")
            if old_name:
                editable_selectors.append({"scope": "subckt_name", "name": old_name})
                editable_selectors.append({"scope": "subckt_instance_targets", "name": old_name})
        elif kind in {"subckt_port_swap", "subckt_port_add", "subckt_port_delete"}:
            subckt_name = target.get("subckt_name")
            if subckt_name:
                editable_selectors.append({"scope": "subckt_ports", "name": subckt_name})
                editable_selectors.append({"scope": "subckt_instance_nodes", "name": subckt_name})
    return {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": FAMILY,
        "representation": "spice_netlist",
        "source_artifact": {"path": str(case_dir / "source.sp"), "format": "spice", "encoding": "utf-8"},
        "expected_artifact": {"path": str(case_dir / "expected.sp"), "format": "spice", "encoding": "utf-8"},
        "edit_intent": {"instruction": instruction, "dialect": "spice", "structured_targets": structured_targets},
        "editable_region": {
            "mode": "custom",
            "selectors": editable_selectors,
            "description": "Only the designated compound-edit rewrite regions may change.",
        },
        "protected_region": {
            "mode": "custom",
            "selectors": [{"scope": "all_except_compound_selectors", "selectors": editable_selectors}],
            "description": "All statements outside the compound-edit rewrite regions must remain unchanged.",
        },
        "oracle_ref": {"id": "oracle.ir_match", "version": "0.1.0"},
        "constraints": {
            "normalization_policy": "spice_ir_v0",
            "required_checks": ["ir_match"],
            "forbidden_transforms": ["device_rename", "statement_reorder_with_semantic_change", "dialect_translation"],
        },
        "metadata": {
            "status": "candidate",
            "tags": ["spice", "compound_edit", "generated", "tier_basic", difficulty_tag],
            "difficulty": difficulty,
            "owner": "benchmark-core",
            "release_notes": "Auto-generated basic-tier configurable compound edit case.",
        },
        "generator": generator_info,
        "notes": "Basic-tier compound edit: an ordered sequence of basic edits applied to the same netlist.",
    }


def generate(
    input_path: Path,
    output_root: Path,
    seed: int,
    count: int = 1,
    num_steps: int = 3,
    step_library: list[str] | None = None,
    forced_sequence: list[str] | None = None,
    scope_mode: str = "flat",
) -> list[Path]:
    rng = random.Random(seed)
    if scope_mode not in {"flat", "subckt_internal"}:
        raise ValueError("scope_mode must be one of: flat, subckt_internal")
    if step_library is None:
        if scope_mode == "subckt_internal":
            step_library = list(SUBCKT_INTERNAL_DEFAULT_STEP_LIBRARY)
        else:
            step_library = list(DEFAULT_STEP_LIBRARY)
    blocks = split_blocks(input_path.read_text(encoding="utf-8"))
    created: list[Path] = []

    unknown = sorted({k for k in step_library if k not in STEP_FN_BY_KIND})
    if unknown:
        raise ValueError(f"Unknown step kinds: {unknown}. Supported: {sorted(STEP_FN_BY_KIND)}")
    if scope_mode == "subckt_internal":
        banned = {"subckt_edit", "subckt_port_swap", "subckt_port_add", "subckt_port_delete", "rename_propagation"}
        disallowed = sorted({k for k in step_library if k in banned})
        if disallowed:
            raise ValueError(f"scope_mode=subckt_internal does not support step kinds: {disallowed}")

    if forced_sequence is not None:
        if len(forced_sequence) != num_steps:
            raise ValueError("--sequence must have exactly --num-steps entries")
        for kind in forced_sequence:
            if kind not in STEP_FN_BY_KIND:
                raise ValueError(f"Unknown step kind in --sequence: {kind}")

    for index, block in enumerate(blocks, start=1):
        if len(created) >= count:
            break
        case_id = parse_case_id(block, index)
        case_dir = output_root / case_id
        case_dir.mkdir(parents=True, exist_ok=True)

        attempts = 0
        skipped = False
        while True:
            attempts += 1
            if attempts > 80:
                print(f"  [SKIP] {case_id}: no valid {num_steps}-step compound sequence after {attempts} attempts", file=sys.stderr)
                skipped = True
                break

            if forced_sequence is not None:
                sequence = list(forced_sequence)
            else:
                # Sample without replacement when possible; otherwise allow repeats but
                # we still enforce disjoint device targets via blocked_devices.
                if num_steps <= len(step_library):
                    sequence = rng.sample(step_library, k=num_steps)
                else:
                    sequence = [rng.choice(step_library) for _ in range(num_steps)]

            working = list(block)
            structured_targets: list[dict] = []
            step_instructions: list[str] = []
            rewrite_devices: set[str] = set()
            # Per-scope lock: subckt_internal mode tracks edited devices per
            # subckt namespace (key = subckt name, or None for flat scope), so
            # same-named devices in different subckts are not falsely blocked.
            blocked_per_scope: dict[str | None, set[str]] = {}
            subckt_scope = None
            scope_prefix = ""
            step_scope_subckts: list[str] = []
            if scope_mode == "subckt_internal":
                regions = find_subckt_regions(working)
                if not regions:
                    ok = False
                    continue
                scope_prefix = (
                    "Scope: for each step, apply edits only inside the selected subckt body "
                    "(selected per step; repeats are allowed). Do not edit anything outside subckt bodies. "
                )
            ok = True

            for kind in sequence:
                step_fn = STEP_FN_BY_KIND[kind]
                try:
                    if scope_mode == "subckt_internal":
                        # Recompute regions on each step from current working netlist so
                        # edits from previous steps are reflected in scope boundaries.
                        regions = find_subckt_regions(working)
                        if not regions:
                            raise ValueError("No subckt regions for subckt_internal scope")
                        subckt_scope = dict(rng.choice(regions))
                        step_scope_subckts.append(subckt_scope["name"])
                    scope_key = subckt_scope["name"] if subckt_scope is not None else None
                    blocked_devices = blocked_per_scope.setdefault(scope_key, set())
                    working, step_targets, step_text, touched = _apply_step_with_optional_scope(
                        working, step_fn, rng, blocked_devices, subckt_scope
                    )
                except ValueError:
                    ok = False
                    break
                if scope_mode == "subckt_internal" and subckt_scope is not None:
                    for target in step_targets:
                        target["scope_subckt"] = subckt_scope["name"]
                    step_text = f"[subckt={subckt_scope['name']}] {step_text}"
                structured_targets.extend(step_targets)
                step_instructions.append(step_text)
                rewrite_devices.update(touched)
                blocked_per_scope[scope_key].update(touched)

            if ok:
                prompt_suffix = rng.choice(PROMPT_SUFFIXES)
                instruction_text = (
                    _render_compound_instruction_with_scope(scope_prefix, step_instructions, prompt_suffix)
                    if scope_prefix
                    else _render_compound_instruction(step_instructions, prompt_suffix)
                )
                generator_info = {
                    "base_group": "mixed_seed",
                    "task_template": "basic_compound_edit_sequence",
                    "strategy": "configured_sequence",
                    "seed": seed,
                    "sequence": sequence,
                    "num_steps": num_steps,
                    "step_library": step_library,
                    "scope_mode": scope_mode,
                    "attempts": attempts,
                }
                if step_scope_subckts:
                    generator_info["step_scope_subckts"] = step_scope_subckts
                if spice_lines_are_noop(block, working):
                    ok = False
                    continue
                write_text(case_dir / "source.sp", block)
                write_text(case_dir / "expected.sp", working)
                (case_dir / "case.json").write_text(
                    json.dumps(
                        build_case_json(
                            case_id,
                            case_dir,
                            structured_targets,
                            step_instructions,
                            prompt_suffix,
                            generator_info,
                            instruction_override=instruction_text,
                        ),
                        indent=2,
                    )
                    + "\n",
                    encoding="utf-8",
                )
                created.append(case_dir)
                break

        if skipped:
            continue

    if len(created) < count:
        print(f"  [WARN] Only generated {len(created)}/{count} cases; some circuits were skipped.", file=sys.stderr)
    return created


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate basic_compound_edit_sequence cases (configurable ordered N-step basic edits).")
    parser.add_argument("input", help="Path to the input multi-netlist SPICE file")
    parser.add_argument("--output-root", default="benchmark/cases/generated_basic_compound_edit_sequence")
    parser.add_argument("--seed", type=int, default=0)
    parser.add_argument("--count", type=int, default=3, help="Number of cases to generate (default: 3)")
    parser.add_argument("--num-steps", type=int, default=3, help="Number of sequential steps per case (default: 3)")
    parser.add_argument("--step-library", default=None, help="Comma-separated step kinds to sample from. Default depends on --scope-mode.")
    parser.add_argument("--sequence", default=None, help="Optional comma-separated explicit ordered sequence; must match --num-steps.")
    parser.add_argument("--scope-mode", default="flat", choices=["flat", "subckt_internal"], help="Step application scope.")
    args = parser.parse_args()

    step_library = _parse_csv(args.step_library) if args.step_library else None
    forced_sequence = _parse_csv(args.sequence) if args.sequence else None

    created = generate(
        Path(args.input),
        Path(args.output_root),
        args.seed,
        args.count,
        args.num_steps,
        step_library,
        forced_sequence,
        args.scope_mode,
    )
    print(json.dumps({"seed": args.seed, "count": args.count, "num_steps": args.num_steps, "scope_mode": args.scope_mode, "generated_cases": [str(p) for p in created]}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
