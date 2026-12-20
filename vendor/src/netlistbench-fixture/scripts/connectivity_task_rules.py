#!/usr/bin/env python3


CONNECTIVITY_EDIT_RULES = [
    {
        "rule_id": "mos_pin_reconnect",
        "device_kind": "mos",
        "roles": ["drain", "gate", "source", "bulk"],
        "instruction_templates": [
            "Reconnect the {role} of {device} to {new_node}.",
            "Change the connection of {device} terminal {role} to {new_node}.",
            "Move the {role} node of {device} to {new_node}."
        ],
    },
    {
        # Harder variant: explicitly target only the gate. Helps probe pin-role understanding.
        "rule_id": "mos_gate_reconnect_only",
        "device_kind": "mos",
        "roles": ["gate"],
        "instruction_templates": [
            "Reconnect only the gate of {device} to {new_node}.",
            "Change {device} gate connection to {new_node}.",
            "Move the gate node of {device} to {new_node}."
        ],
    },
    {
        # Harder variant: bulk reconnect is easy to get wrong (source/bulk swap).
        "rule_id": "mos_bulk_reconnect_only",
        "device_kind": "mos",
        "roles": ["bulk"],
        "instruction_templates": [
            "Reconnect only the bulk of {device} to {new_node}.",
            "Change {device} bulk connection to {new_node}.",
            "Move the bulk node of {device} to {new_node}."
        ],
    },
    {
        # Two-terminal devices keep "from X" for disambiguation: terminal_1/terminal_2
        # have no physical label, so the model needs the current node to identify which end.
        "rule_id": "two_terminal_reconnect",
        "device_kind": "two_terminal",
        "roles": ["terminal_1", "terminal_2"],
        "instruction_templates": [
            "Reconnect {device} from {old_node} to {new_node}.",
            "Change the connection of {device} from {old_node} to {new_node}.",
            "Move the node of {device} from {old_node} to {new_node}."
        ],
    },
    {
        # Polarity-aware variant: only meaningful for ordered devices (V/I).
        # R/C are symmetric two-terminals, so "first/second terminal" wording
        # would create a false signal under the IR oracle (which compares R/C
        # nodes as sets).
        "rule_id": "two_terminal_reconnect_pin1",
        "device_kind": "two_terminal",
        "applies_to_kinds": {"voltage_source", "current_source"},
        "roles": ["terminal_1"],
        "instruction_templates": [
            "Reconnect the terminal of {device} from {old_node} to {new_node}.",
            "Change the node {old_node} of {device} to {new_node}.",
            "Move {device} from {old_node} to {new_node}."
        ],
    },
    {
        "rule_id": "two_terminal_reconnect_pin2",
        "device_kind": "two_terminal",
        "applies_to_kinds": {"voltage_source", "current_source"},
        "roles": ["terminal_2"],
        "instruction_templates": [
            "Reconnect the terminal of {device} from {old_node} to {new_node}.",
            "Change the node {old_node} of {device} to {new_node}.",
            "Move {device} from {old_node} to {new_node}."
        ],
    },
]

EXCLUDED_DEVICE_NAMES = {"VDD"}


RULE_BY_ID = {rule["rule_id"]: rule for rule in CONNECTIVITY_EDIT_RULES}


def render_connectivity_instruction(rule: dict, device: str, role: str, old_node: str, new_node: str, variant_index: int) -> str:
    template = rule["instruction_templates"][variant_index % len(rule["instruction_templates"])]
    role_label = role.replace("_", " ")
    return template.format(device=device, role=role_label, old_node=old_node, new_node=new_node)
