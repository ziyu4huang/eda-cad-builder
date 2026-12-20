#!/usr/bin/env python3

import random


EXCLUDED_DEVICE_NAMES = {"VDD"}


TWO_TERMINAL_REPLACEMENT_RULES = [
    {
        "rule_id": "replace_with_resistor",
        "device_kind": "resistor",
        "prefix": "R",
        "value_candidates": ["100", "330", "1k", "2.2k", "4.7k", "10k", "2e4", "47k"],
        "instruction_templates": [
            "Replace {old_device} with a {value}Ohm resistor {new_device}.",
            "Remove {old_device} and insert resistor {new_device} with {value}Ohm.",
            "Substitute {old_device} with resistor {new_device} with {value}Ohm resistance."
        ],
    },
    {
        "rule_id": "replace_with_capacitor",
        "device_kind": "capacitor",
        "prefix": "C",
        "value_candidates": ["0.2p", "0.4p", "1p", "2p", "2e-12", "3p", "10p"],
        "instruction_templates": [
            "Replace {old_device} with a capacitor {new_device} with capacitance {value}F.",
            "Remove {old_device} and insert capacitor {new_device} with {value}F capacitance.",
            "Substitute {old_device} with capacitor {new_device} with capacitance {value}F."
        ],
    },
    {
        "rule_id": "replace_with_inductor",
        "device_kind": "inductor",
        "prefix": "L",
        "value_candidates": ["1n", "2n", "10n", "22n", "47n", "100n"],
        "instruction_templates": [
            "Replace {old_device} with an inductor {new_device} with inductance {value}H.",
            "Remove {old_device} and insert inductor {new_device} with {value}H inductance.",
            "Substitute {old_device} with inductor {new_device} with inductance {value}H."
        ],
    },
    {
        "rule_id": "replace_with_voltage_source",
        "device_kind": "voltage_source",
        "prefix": "V",
        "value_candidates": ["0.6", "0.9", "1.2", "1.8"],
        "instruction_templates": [
            "Replace {old_device} with a voltage source {new_device} with {value}V. Voltage polarity: + at {n1}.",
            "Remove {old_device} and insert voltage source {new_device} with {value}V. Voltage polarity: - at {n2}.",
            "Substitute {old_device} with voltage source {new_device} using voltage {value}V. {n1} is the positive terminal."
        ],
    },
    {
        "rule_id": "replace_with_current_source",
        "device_kind": "current_source",
        "prefix": "I",
        "value_candidates": ["5u", "20u", "35u", "5e-5", "75u", "100u"],
        "instruction_templates": [
            "Replace {old_device} with a {value}A current source {new_device} from {n1} to {n2}.",
            "Remove {old_device} and insert current source {new_device} with current {value}A. Positive direction: towards {n2}.",
            "Substitute {old_device} with current source {new_device} using current {value}A. Positive direction: towards {n2}."
        ],
    },
]


MOS_REPLACEMENT_RULE = {
    "rule_id": "replace_with_mos",
    "device_kind": "mos",
    "prefix": "M",
    # Use uppercase to match the canonical style of the curated DB netlists.
    # Parsers normalize case, but prompt/expected consistency reduces ambiguity for LLMs.
    "model_candidates": ["NMOS", "PMOS"],
    "width_candidates": ["0.35u", "0.5u", "0.8u", "1u", "2e-6", "4u", "8u"],
    "length_candidates": ["0.18u", "0.24u", "2.4e-7", "0.35u", "0.5u"],
    "instruction_templates": [
        "Replace {old_device} with transistor {new_device} on source {n3}, gate {n2}, drain {n1}, bulk {n4}, using {model}, width {w}, and length {l}.",
        "Remove {old_device} and insert {model} device {new_device} connected to gate {n2}, source {n3}, bulk {n4} and drain {n1}, with w={w} and l={l}.",
        "Substitute {old_device} with MOS transistor {new_device} with width {w} and length {l} {model}. Connect source to {n3}, gate to {n2}, drain to {n1} and bulk to {n4}."
    ],
}


def choose_value(rule: dict, rng: random.Random) -> str:
    return rng.choice(rule["value_candidates"])


def choose_mos_payload(rng: random.Random) -> dict:
    return {
        "model": rng.choice(MOS_REPLACEMENT_RULE["model_candidates"]),
        "w": rng.choice(MOS_REPLACEMENT_RULE["width_candidates"]),
        "l": rng.choice(MOS_REPLACEMENT_RULE["length_candidates"]),
    }


def render_two_terminal_instruction(rule: dict, old_device: str, new_device: str, n1: str, n2: str, value: str, variant_index: int) -> str:
    template = rule["instruction_templates"][variant_index % len(rule["instruction_templates"])]
    return template.format(old_device=old_device, new_device=new_device, n1=n1, n2=n2, value=value)


def render_mos_instruction(old_device: str, new_device: str, n1: str, n2: str, n3: str, n4: str, model: str, w: str, l: str, variant_index: int) -> str:
    template = MOS_REPLACEMENT_RULE["instruction_templates"][variant_index % len(MOS_REPLACEMENT_RULE["instruction_templates"])]
    return template.format(old_device=old_device, new_device=new_device, n1=n1, n2=n2, n3=n3, n4=n4, model=model, w=w, l=l)
