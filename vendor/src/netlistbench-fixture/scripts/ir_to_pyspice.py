#!/usr/bin/env python3

from __future__ import annotations

import keyword
import re

from eval_ir_match import top_level_view


def _py_ident(name: str) -> str:
    cleaned = re.sub(r"[^0-9a-zA-Z_]", "_", name.strip())
    if not cleaned:
        cleaned = "Subckt"
    if cleaned[0].isdigit():
        cleaned = f"S_{cleaned}"
    if keyword.iskeyword(cleaned):
        cleaned = f"{cleaned}_"
    return cleaned


def _node_expr(node: str, *, scope_var: str) -> str:
    lowered = node.strip().lower()
    if lowered in {"0", "gnd"}:
        return f"{scope_var}.gnd"
    return repr(lowered)


def _scalar_raw(value) -> str:
    if isinstance(value, dict) and isinstance(value.get("raw"), str):
        return value["raw"]
    if value is None:
        return "none"
    return str(value)


def _emit_device_call(dev: dict, *, scope: str) -> str:
    kind = dev.get("kind")
    name = str(dev.get("name", ""))
    if not name:
        raise ValueError("Device missing name")
    prefix = name[0].upper()
    suffix = name[1:]

    if kind in {"resistor", "capacitor", "inductor", "voltage_source", "current_source"}:
        nodes = dev.get("nodes")
        value = dev.get("value")
        if not isinstance(nodes, list) or len(nodes) != 2:
            raise ValueError(f"{name} nodes must be a 2-list")
        n1 = _node_expr(nodes[0], scope_var=scope)
        n2 = _node_expr(nodes[1], scope_var=scope)
        return f"{scope}.{prefix}({suffix!r}, {n1}, {n2}, {_scalar_raw(value)!r})"

    if kind == "diode":
        nodes = dev.get("nodes")
        model = dev.get("model")
        if not isinstance(nodes, list) or len(nodes) != 2:
            raise ValueError(f"{name} nodes must be a 2-list")
        n1 = _node_expr(nodes[0], scope_var=scope)
        n2 = _node_expr(nodes[1], scope_var=scope)
        return f"{scope}.D({suffix!r}, {n1}, {n2}, {str(model)!r})"

    if kind == "mos":
        nodes = dev.get("nodes")
        model = dev.get("model")
        if not isinstance(nodes, list) or len(nodes) < 4:
            raise ValueError(f"{name} nodes must have at least 4 entries")
        d, g, s, b = (_node_expr(nodes[i], scope_var=scope) for i in range(4))
        params = dev.get("params", {}) or {}
        if not isinstance(params, dict):
            raise ValueError(f"{name} params must be a dict")
        kw = ", ".join(f"{k}={_scalar_raw(v)!r}" for k, v in sorted(params.items()))
        kw_text = f", {kw}" if kw else ""
        return f"{scope}.M({suffix!r}, {d}, {g}, {s}, {b}, {str(model)!r}{kw_text})"

    if kind == "subckt_instance":
        nodes = dev.get("nodes")
        subckt = dev.get("subckt")
        if not isinstance(nodes, list) or not isinstance(subckt, str):
            raise ValueError(f"{name} invalid subckt_instance fields")
        node_args = ", ".join(_node_expr(node, scope_var=scope) for node in nodes)
        return f"{scope}.X({suffix!r}, {subckt!r}, {node_args})" if node_args else f"{scope}.X({suffix!r}, {subckt!r})"

    raise ValueError(f"Unsupported IR device kind: {kind}")


def ir_to_pyspice_lines(ir: dict, *, title: str = "crcb_case") -> list[str]:
    """
    Emit a PySpice-like Circuit Python file that is parseable by `scripts/pyspice_to_ir.py`.

    The output is not meant to be executed without PySpice installed; it is a
    structured text representation used to test representation invariance via IR.
    """
    if not isinstance(ir, dict):
        raise ValueError("IR must be a dict")
    top = top_level_view(ir)
    subckts = ir.get("subckts", {}) or {}
    if not isinstance(subckts, dict):
        raise ValueError("Malformed IR: missing subckts")

    lines: list[str] = [
        "from PySpice.Spice.Netlist import Circuit",
    ]
    if subckts:
        lines.append("from PySpice.Spice.Netlist import SubCircuitFactory")
    lines.extend(["", f"circuit = Circuit({title!r})", ""])

    # Emit subckt classes first.
    #
    # IMPORTANT: preserve insertion order of `devices` to keep statement order
    # aligned with the (possibly shuffled) source netlist/IR.
    #
    # Note: the order of subckt definitions themselves is not semantically
    # meaningful in v0.1, but keeping a stable order improves determinism.
    for subckt_name, entry in subckts.items():
        if not isinstance(entry, dict):
            continue
        # pyspice_to_ir normalizes identifiers via `normalize_atom`, so use a
        # stable lower-case class name to ensure `circuit.subcircuit(...)`
        # references resolve correctly.
        class_name = _py_ident(f"subckt_{subckt_name}").lower()
        ports = entry.get("ports", [])
        if not isinstance(ports, list):
            ports = []
        lines.append(f"class {class_name}(SubCircuitFactory):")
        lines.append(f"    __name__ = {str(subckt_name)!r}")
        port_text = ", ".join(repr(str(p)) for p in ports)
        # Single-element tuple needs trailing comma: ('a',) not ('a')
        if len(ports) == 1:
            port_text += ","
        lines.append(f"    __nodes__ = ({port_text})")
        lines.append("    def __init__(self):")
        lines.append("        super().__init__()")
        devices = entry.get("devices", {}) or {}
        if not isinstance(devices, dict):
            devices = {}
        for dev_name, dev in devices.items():
            if not isinstance(dev, dict):
                continue
            # Ensure stable device name.
            dev = dict(dev)
            dev.setdefault("name", dev_name)
            call = _emit_device_call(dev, scope="self")
            lines.append(f"        {call}")
        lines.append("")

    # Register referenced subckts (pyspice_to_ir only retains referenced ones).
    for subckt_name in subckts:
        class_name = _py_ident(f"subckt_{subckt_name}").lower()
        lines.append(f"circuit.subcircuit({class_name}())")
    if subckts:
        lines.append("")

    # Emit top-level devices.
    top_devices = top.get("devices", {}) or {}
    if not isinstance(top_devices, dict):
        raise ValueError("Malformed IR: devices must be a dict")
    for dev_name, dev in top_devices.items():
        if not isinstance(dev, dict):
            continue
        dev = dict(dev)
        dev.setdefault("name", dev_name)
        lines.append(_emit_device_call(dev, scope="circuit"))

    lines.append("")
    return lines
