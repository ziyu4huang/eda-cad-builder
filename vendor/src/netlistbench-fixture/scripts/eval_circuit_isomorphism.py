#!/usr/bin/env python3
"""
Verify structural (graph-isomorphic) equivalence between two circuit artifacts.

Unlike eval_representation_ir_equivalence.py, which requires identical device
and node names, this tool checks whether two circuits have the same topology
and parameters regardless of naming.  It is intended for validating isomorphic
case labels, not for evaluating model outputs (where name preservation matters).

Algorithm
---------
Each circuit is modelled as a bipartite graph:

  - Device nodes  labelled with (kind, frozenset_of_params)  — no name
  - Net nodes     labelled "ground" for net "0", else "internal"
  - Edges         labelled with pin-role index within the device's node list

Two circuits are isomorphic iff networkx.is_isomorphic() finds a bijection
between their graphs that respects node labels and edge labels.
"""

import argparse
import json
from pathlib import Path

import networkx as nx
from networkx.algorithms import isomorphism

from eval_ir_match import format_normalized_ir, parse_input_to_ir

GROUND_NETS = {"0", "gnd"}


def _net_label(net: str) -> str:
    return "ground" if net.lower() in GROUND_NETS else "internal"


def _param_value(v: object) -> str:
    """Return a canonical string for a scalar parameter value."""
    if isinstance(v, dict):
        if "numeric" in v:
            return str(v["numeric"])
        if "raw" in v:
            return str(v["raw"])
    return str(v)


def _device_label(device: dict) -> tuple:
    """Return a hashable label for a device that ignores its name."""
    kind = device.get("kind", "unknown")

    params: dict = device.get("params", {})
    if not params and "value" in device:
        params = {"value": device["value"]}

    param_key = frozenset(
        (k, _param_value(v)) for k, v in params.items()
    )

    model = device.get("model", "")

    return (kind, model, param_key)


def ir_to_graph(ir: dict) -> nx.Graph:
    """Convert a normalised IR dict to a bipartite circuit graph."""
    devices: dict = ir.get("devices", {})
    if not isinstance(devices, dict):
        top = ir.get("top_level", ir)
        devices = top.get("devices", {})

    G = nx.Graph()

    for dev_idx, (dev_name, dev) in enumerate(devices.items()):
        d_node = f"D:{dev_idx}"
        G.add_node(d_node, ntype="device", label=_device_label(dev))

        nodes_list: list = dev.get("nodes", [])
        for pin_idx, net in enumerate(nodes_list):
            net_str = str(net).lower()
            n_node = f"N:{net_str}"
            if n_node not in G:
                G.add_node(n_node, ntype="net", label=_net_label(net_str))
            G.add_edge(d_node, n_node, pin=pin_idx)

    return G


def _node_match(n1_attrs: dict, n2_attrs: dict) -> bool:
    if n1_attrs["ntype"] != n2_attrs["ntype"]:
        return False
    return n1_attrs["label"] == n2_attrs["label"]


def _edge_match(e1_attrs: dict, e2_attrs: dict) -> bool:
    return e1_attrs["pin"] == e2_attrs["pin"]


def are_isomorphic(ir_a: dict, ir_b: dict) -> tuple[bool, list[dict]]:
    """
    Return (is_isomorphic, diagnostics).

    diagnostics is empty on success; contains one entry on failure.
    """
    G_a = ir_to_graph(ir_a)
    G_b = ir_to_graph(ir_b)

    n_dev_a = sum(1 for _, d in G_a.nodes(data=True) if d["ntype"] == "device")
    n_dev_b = sum(1 for _, d in G_b.nodes(data=True) if d["ntype"] == "device")

    if n_dev_a != n_dev_b:
        return False, [
            {
                "code": "DEVICE_COUNT_MISMATCH",
                "layer": "structural",
                "message": f"Circuit A has {n_dev_a} devices, circuit B has {n_dev_b}.",
                "severity": "error",
                "details": {"a_device_count": n_dev_a, "b_device_count": n_dev_b},
            }
        ]

    GM = isomorphism.GraphMatcher(G_a, G_b, node_match=_node_match, edge_match=_edge_match)
    if GM.is_isomorphic():
        return True, []

    return False, [
        {
            "code": "NOT_ISOMORPHIC",
            "layer": "structural",
            "message": (
                "No structure-preserving bijection found between the two circuits. "
                "They differ in topology, device types, or parameter values."
            ),
            "severity": "error",
            "details": {},
        }
    ]


def check_files(
    path_a: Path,
    fmt_a: str,
    path_b: Path,
    fmt_b: str,
) -> dict:
    ir_a = format_normalized_ir(parse_input_to_ir(path_a, fmt_a))
    ir_b = format_normalized_ir(parse_input_to_ir(path_b, fmt_b))
    passed, diagnostics = are_isomorphic(ir_a, ir_b)
    return {
        "a_path": str(path_a),
        "b_path": str(path_b),
        "a_format": fmt_a,
        "b_format": fmt_b,
        "pass": passed,
        "diagnostics": diagnostics,
    }


def main() -> int:
    parser = argparse.ArgumentParser(
        description=(
            "Check graph-isomorphic equivalence between two circuit artifacts, "
            "ignoring device/node naming."
        )
    )
    parser.add_argument("a", help="Path to artifact A")
    parser.add_argument("b", help="Path to artifact B")
    parser.add_argument(
        "--a-format",
        choices=["spice", "pyspice", "ir"],
        required=True,
        help="Format of artifact A",
    )
    parser.add_argument(
        "--b-format",
        choices=["spice", "pyspice", "ir"],
        required=True,
        help="Format of artifact B",
    )
    parser.add_argument("--pretty", action="store_true", help="Pretty-print JSON output")
    args = parser.parse_args()

    result = check_files(Path(args.a), args.a_format, Path(args.b), args.b_format)
    indent = 2 if args.pretty else None
    print(json.dumps(result, indent=indent))
    return 0 if result["pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
