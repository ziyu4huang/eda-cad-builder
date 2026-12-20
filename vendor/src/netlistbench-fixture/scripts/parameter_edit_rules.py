#!/usr/bin/env python3

from __future__ import annotations

from decimal import Decimal
import random


MICRO = Decimal("1e-6")
PICO = Decimal("1e-12")
KILO = Decimal("1e3")


def decimal_text(value: Decimal) -> str:
    normalized = value.normalize()
    text = format(normalized, "f")
    if "." in text:
        text = text.rstrip("0").rstrip(".")
    return text or "0"


def parse_numeric_literal(text: str) -> Decimal | None:
    normalized = text.strip().lower()
    try:
        if normalized.endswith("u"):
            return Decimal(normalized[:-1]) * MICRO
        if normalized.endswith("p"):
            return Decimal(normalized[:-1]) * PICO
        if normalized.endswith("k"):
            return Decimal(normalized[:-1]) * KILO
        return Decimal(normalized)
    except Exception:
        return None


def render_with_styles(value: Decimal, styles: list[str], unit: str | None) -> list[str]:
    rendered: list[str] = []
    for style in styles:
        if style == "unit_suffix":
            if unit == "u":
                rendered.append(f"{decimal_text(value / MICRO)}u")
            elif unit == "p":
                rendered.append(f"{decimal_text(value / PICO)}p")
            elif unit == "k":
                rendered.append(f"{decimal_text(value / KILO)}k")
            elif unit is None:
                rendered.append(decimal_text(value))
        elif style == "scientific":
            rendered.append(format(value.normalize(), "e"))
        elif style == "plain":
            rendered.append(decimal_text(value))
    unique: list[str] = []
    for item in rendered:
        if item not in unique:
            unique.append(item)
    return unique


PARAMETER_EDIT_RULES = [
    {
        "rule_id": "mos_width",
        "device_kind": "mos",
        "field": "w",
        "field_label": "width",
        "semantic_values": [
            Decimal("0.5e-6"),
            Decimal("1e-6"),
            Decimal("2e-6"),
            Decimal("4e-6")
        ],
        "render_styles": ["unit_suffix", "scientific", "plain"],
        "preferred_unit": "u",
        "instruction_templates": [
            "Change the width of transistor {device} to {new_value}.",
            "Set the width of {device} to {new_value}.",
            "Update transistor {device} so that W={new_value}."
        ]
    },
    {
        "rule_id": "mos_length",
        "device_kind": "mos",
        "field": "l",
        "field_label": "length",
        "semantic_values": [
            Decimal("0.18e-6"),
            Decimal("0.24e-6"),
            Decimal("0.35e-6"),
            Decimal("0.5e-6")
        ],
        "render_styles": ["unit_suffix", "scientific", "plain"],
        "preferred_unit": "u",
        "instruction_templates": [
            "Change the length of transistor {device} to {new_value}.",
            "Set the length of {device} to {new_value}.",
            "Update transistor {device} so that L={new_value}."
        ]
    },
    {
        "rule_id": "resistor_value",
        "device_kind": "resistor",
        "field": "value",
        "field_label": "resistance",
        "semantic_values": [
            Decimal("1000"),
            Decimal("4700"),
            Decimal("6800"),
            Decimal("10000"),
            Decimal("15000"),
            Decimal("20000")
        ],
        "render_styles": ["unit_suffix", "scientific", "plain"],
        "preferred_unit": "k",
        "instruction_templates": [
            "Change resistor {device} to {new_value}Ohm resistance.",
            "Set the resistance of resistor {device} to {new_value}Ohm.",
            "Update {device} so that its resistance is {new_value}Ohm."
        ]
    },
    {
        "rule_id": "capacitor_value",
        "device_kind": "capacitor",
        "field": "value",
        "field_label": "capacitance",
        "semantic_values": [
            Decimal("0.4e-12"),
            Decimal("0.8e-12"),
            Decimal("1e-12"),
            Decimal("1.5e-12"),
            Decimal("2e-12"),
            Decimal("3e-12")
        ],
        "render_styles": ["unit_suffix", "scientific", "plain"],
        "preferred_unit": "p",
        "instruction_templates": [
            "Change capacitor {device} to {new_value}F capacitance.",
            "Set the capacitance of capacitor {device} to {new_value}F.",
            "Update {device} so that its capacitance is {new_value}F."
        ]
    },
    {
        "rule_id": "voltage_source_value",
        "device_kind": "voltage_source",
        "field": "value",
        "field_label": "voltage",
        "semantic_values": [
            Decimal("0.6"),
            Decimal("0.82"),
            Decimal("0.9"),
            Decimal("1.2"),
            Decimal("1.8"),
            Decimal("2.5")
        ],
        "render_styles": ["scientific", "plain"],
        "preferred_unit": None,
        "excluded_devices": ["VDD"],
        "instruction_templates": [
            "Change voltage source {device} to {new_value}V voltage.",
            "Set the voltage of source {device} to {new_value}V.",
            "Update {device} so that its voltage is {new_value}V."
        ]
    },
    {
        "rule_id": "current_source_value",
        "device_kind": "current_source",
        "field": "value",
        "field_label": "current",
        "semantic_values": [
            Decimal("20e-6"),
            Decimal("35e-6"),
            Decimal("40e-6"),
            Decimal("50e-6"),
            Decimal("75e-6")
        ],
        "render_styles": ["unit_suffix", "scientific", "plain"],
        "preferred_unit": "u",
        "instruction_templates": [
            "Change current source {device} to {new_value}A current.",
            "Set the current of source {device} to {new_value}A.",
            "Update {device} so that its current is {new_value}A."
        ]
    }
]


RULE_BY_ID = {rule["rule_id"]: rule for rule in PARAMETER_EDIT_RULES}


def candidate_new_values(rule: dict, old_value: str) -> list[str]:
    old_semantic = parse_numeric_literal(old_value)
    candidates: list[str] = []
    for semantic_value in rule["semantic_values"]:
        if old_semantic is not None and semantic_value == old_semantic:
            continue
        for candidate in render_with_styles(semantic_value, rule["render_styles"], rule["preferred_unit"]):
            if candidate.lower() != old_value.strip().lower() and candidate not in candidates:
                candidates.append(candidate)
    return candidates


def choose_new_value(rule: dict, old_value: str, rng: random.Random | None = None) -> str:
    candidates = candidate_new_values(rule, old_value)
    if candidates:
        return rng.choice(candidates) if rng is not None else candidates[0]
    fallback = render_with_styles(rule["semantic_values"][0], rule["render_styles"], rule["preferred_unit"])
    return fallback[0]


def render_instruction(rule: dict, device: str, old_value: str, new_value: str, variant_index: int = 0) -> str:
    templates = rule["instruction_templates"]
    template = templates[variant_index % len(templates)]
    return template.format(
        device=device,
        old_value=old_value,
        new_value=new_value,
        field=rule["field"],
        field_label=rule["field_label"],
    )


def is_candidate_allowed(rule: dict, device_name: str) -> bool:
    excluded = {name.upper() for name in rule.get("excluded_devices", [])}
    return device_name.upper() not in excluded
