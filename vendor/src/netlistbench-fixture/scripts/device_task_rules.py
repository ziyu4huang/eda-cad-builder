#!/usr/bin/env python3

from __future__ import annotations

import random


DEVICE_ADD_RULES = [
    {
        "rule_id": "add_resistor",
        "device_kind": "resistor",
        "prefix": "R",
        "value_candidates": ["1k", "4.7k", "10k", "2e4", "17"],
        "instruction_templates": [
            "Add resistor {device} with resistance {value}Ohm, between {n1} and {n2}.",
            "Insert a {value}Ohm resistor named {device} between {n1} and {n2}.",
            "Between {n1} and {n2} add {value}Ohm resistor {device}."
        ]
    },
    {
        "rule_id": "add_capacitor",
        "device_kind": "capacitor",
        "prefix": "C",
        "value_candidates": ["0.4p", "100p", "2e-12", "3p"],
        "instruction_templates": [
            "Add capacitor {device} with capacitance {value}F, between {n1} and {n2}.",
            "Insert a {value}F capacitor named {device} between {n1} and {n2}.",
            "Between {n1} and {n2} add {value}F capacitor {device}."
        ]
    },
    {
        "rule_id": "add_inductor",
        "device_kind": "inductor",
        "prefix": "L",
        "value_candidates": ["1n", "10n", "47n", "100n"],
        "instruction_templates": [
            "Add inductor {device} with inductance {value}H, between {n1} and {n2}.",
            "Insert a {value}H inductor named {device} between {n1} and {n2}.",
            "Between {n1} and {n2} add {value}H inductor {device}."
        ]
    },
    {
        "rule_id": "add_voltage_source",
        "device_kind": "voltage_source",
        "prefix": "V",
        "value_candidates": ["0.6", "0.9", "1.2", "1.8"],
        "instruction_templates": [
            "Add a voltage source {device} between {n2} and {n1} with {value}V voltage. Voltage polarity: + at {n1}.",
            "Add {value}V {device} as a voltage source between {n1} and {n2}. Voltage polarity: + at {n1}.",
            "Between {n2} and {n1} add {device} with {value}V voltage as a voltage source. {n1} is the positive terminal."
        ]
    },
    {
        "rule_id": "add_current_source",
        "device_kind": "current_source",
        "prefix": "I",
        "value_candidates": ["20u", "35u", "5e-5", "75u"],
        "instruction_templates": [
            "Add current source {device} with current {value}A from {n1} to {n2}.",
            "Add {value}A {device} as a current source between {n2} and {n1}. Positive direction: towards {n2}.",
            "Between {n1} and {n2} add {device} as a current source with current {value}A. Negative direction: towards {n1}."
        ]
    },
    {
        "rule_id": "add_mos",
        "device_kind": "mos",
        "prefix": "M",
        # Use uppercase to match the canonical style of the curated DB netlists.
        # Parsers normalize case, but prompt/expected consistency reduces ambiguity for LLMs.
        "model_candidates": ["NMOS", "PMOS"],
        "width_candidates": ["0.5u", "1u", "2e-6", "4u"],
        "length_candidates": ["0.18u", "2.4e-7", "0.35u"],
        "instruction_templates": [
            "Add {model} transistor {device} with gate {n2}, drain {n1}, source {n3}, bulk {n4}, width {w}, and length {l}.",
            "Insert a {model} device named {device} with source {n3}, drain {n1}, bulk {n4}, gate {n2}, and with w={w} and l={l}.",
            "Add {device} as a MOS transistor with width {w}, and length {l} and with bulk {n4}, source {n3}, drain {n1}, gate {n2}. Transistor type is {model}."
        ]
    }
]


DEVICE_REMOVE_RULE = {
    "rule_id": "remove_device",
    "instruction_templates": [
        "Remove device {device}.",
        "Delete {device}.",
        "Remove {device} only."
    ],
    "excluded_names": {"VDD"},
}


ADD_RULE_BY_ID = {rule["rule_id"]: rule for rule in DEVICE_ADD_RULES}


def render_add_instruction(rule: dict, device: str, n1: str, n2: str, value: str, variant_index: int) -> str:
    template = rule["instruction_templates"][variant_index % len(rule["instruction_templates"])]
    return template.format(device=device, n1=n1, n2=n2, value=value)


def render_add_mos_instruction(rule: dict, device: str, n1: str, n2: str, n3: str, n4: str, model: str, w: str, l: str, variant_index: int) -> str:
    template = rule["instruction_templates"][variant_index % len(rule["instruction_templates"])]
    return template.format(device=device, n1=n1, n2=n2, n3=n3, n4=n4, model=model, w=w, l=l)


def render_remove_instruction(device: str, variant_index: int) -> str:
    template = DEVICE_REMOVE_RULE["instruction_templates"][variant_index % len(DEVICE_REMOVE_RULE["instruction_templates"])]
    return template.format(device=device)


def choose_add_value(rule: dict, rng: random.Random) -> str:
    return rng.choice(rule["value_candidates"])
