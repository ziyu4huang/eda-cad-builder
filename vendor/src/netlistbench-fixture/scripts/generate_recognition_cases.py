#!/usr/bin/env python3
"""Phase 2 — generate recognition cases for v5_clean_recognition.

For each source listed in source_manifest.json, emit one case-dir per
applicable task:

- flat sources: T1, T2a, T2b, T3  (4 cases each)
- subckt sources: T4, T5          (2 cases each)

Each case-dir contains:
  case.json       case manifest (source, task, target, instruction, expected)
  spice.sp        raw SPICE rendering
  pyspice.py      PySpice rendering (via ir_to_pyspice)
  ir.json         pretty IR rendering (via netlist_to_ir)

Determinism: per-source RNG seeded with hash(source_id) ^ 42.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from netlist_to_ir import parse_netlist_file  # noqa: E402
from ir_to_pyspice import ir_to_pyspice_lines  # noqa: E402

REPO = Path(__file__).resolve().parents[1]
SEED = 42

GLOBAL_NETS = {"vdd", "vcc", "vss", "gnd", "vee", "0"}
SYMMETRIC_KINDS = {"resistor", "capacitor", "inductor", "voltage_source", "current_source"}
ASYM_TERMINAL_TAGS = {"mos": ("D", "G", "S", "B"), "bjt": ("C", "B", "E")}

# Kinds that count as the T2b-applicable symmetric pool.
T2B_KINDS = {"resistor", "capacitor", "inductor", "voltage_source", "current_source"}


def is_global_net(name: str) -> bool:
    return name.lower().rstrip("!") in GLOBAL_NETS


def sub_seed(source_id: str) -> int:
    h = int.from_bytes(hashlib.sha256(source_id.encode()).digest()[:8], "big")
    return (h ^ SEED) & 0xFFFFFFFF


def make_rng(source_id: str, task: str) -> np.random.Generator:
    """Per-(source,task) deterministic RNG."""
    s = f"{source_id}::{task}"
    h = int.from_bytes(hashlib.sha256(s.encode()).digest()[:8], "big")
    return np.random.default_rng((h ^ SEED) & 0xFFFFFFFFFFFFFFFF)


# ---------- expected-output builders (mechanical, IR-derived) ----------

def expected_t1(ir: dict, dev_name: str) -> dict:
    """Device params, keys uppercased; values = normalize_scalar dicts."""
    dev = ir["devices"][dev_name]
    params = dev.get("params", {}) or {}
    # IR stored params already normalized (dict via normalize_scalar).
    # The model is asked to return value strings exactly as in the netlist.
    return {k.upper(): v.get("raw") if isinstance(v, dict) else v for k, v in params.items()}


def expected_t2a(ir: dict, dev_name: str) -> dict:
    dev = ir["devices"][dev_name]
    kind = dev["kind"]
    tags = ASYM_TERMINAL_TAGS[kind]
    nodes = dev["nodes"]
    return {tag: nodes[i] for i, tag in enumerate(tags)}


def expected_t2b(ir: dict, dev_name: str) -> dict:
    dev = ir["devices"][dev_name]
    nodes = dev["nodes"]
    return {"n1": nodes[0], "n2": nodes[1]}


def _incidence_atoms_for_net(ir: dict, net: str) -> list[dict]:
    out: list[dict] = []
    for name, dev in ir["devices"].items():
        kind = dev["kind"]
        nodes = dev.get("nodes", [])
        if kind == "mos":
            tags = ASYM_TERMINAL_TAGS["mos"]
            for i, n in enumerate(nodes[:4]):
                if n.lower() == net.lower():
                    out.append({"device": name, "terminal": tags[i]})
        elif kind == "bjt":
            tags = ASYM_TERMINAL_TAGS["bjt"]
            for i, n in enumerate(nodes[:3]):
                if n.lower() == net.lower():
                    out.append({"device": name, "terminal": tags[i]})
        elif kind in SYMMETRIC_KINDS or kind == "diode" or kind == "subckt_instance":
            # Symmetric or opaque: no terminal field.
            for n in nodes:
                if n.lower() == net.lower():
                    out.append({"device": name})
                    break
    return out


def _atom_to_token(atom: dict) -> str:
    """Compact incidence-atom token: 'M1:D' for asymmetric, 'R0' for symmetric."""
    if "terminal" in atom and atom["terminal"] is not None:
        return f"{atom['device']}:{atom['terminal']}"
    return atom["device"]


def expected_t3(ir: dict, net: str) -> dict:
    atoms = _incidence_atoms_for_net(ir, net)
    return {"node": net, "incidents": [_atom_to_token(a) for a in atoms]}


def expected_t4(ir: dict, subckt_name: str) -> dict:
    return {"ports": list(ir["subckts"][subckt_name]["ports"])}


def expected_t5(ir: dict, instance_name: str) -> dict:
    inst = ir["devices"][instance_name]
    sname = inst["subckt"]
    ports = ir["subckts"][sname]["ports"]
    nodes = inst["nodes"]
    return {p: nodes[i] for i, p in enumerate(ports)}


def expected_t6(ir: dict, target: dict) -> dict:
    """Adjacency atoms on the shared net, excluding the queried (device, terminal)."""
    dev = target["device"]
    term = target["terminal"]
    net = target["via_net"]
    all_atoms = _incidence_atoms_for_net(ir, net)
    neighbors = [
        a for a in all_atoms
        if not (a["device"] == dev and a.get("terminal") == term)
    ]
    return {
        "device": dev,
        "terminal": term,
        "neighbors": [_atom_to_token(a) for a in neighbors],
    }


# ---------- target samplers (per spec §3) ----------

def sample_t1_target(ir: dict, rng: np.random.Generator) -> str | None:
    pool = [n for n, d in ir["devices"].items() if d.get("params")]
    if not pool:
        return None
    return pool[int(rng.integers(0, len(pool)))]


def sample_t2a_target(ir: dict, rng: np.random.Generator) -> str | None:
    pool = [n for n, d in ir["devices"].items() if d["kind"] in {"mos", "bjt"}]
    if not pool:
        return None
    return pool[int(rng.integers(0, len(pool)))]


def sample_t2b_target(ir: dict, rng: np.random.Generator) -> str | None:
    pool = [n for n, d in ir["devices"].items() if d["kind"] in T2B_KINDS]
    if not pool:
        return None
    return pool[int(rng.integers(0, len(pool)))]


def sample_t3_target(ir: dict, rng: np.random.Generator) -> str | None:
    """Net with non-global name and incidence-degree in [2, 12]."""
    # degree counts (device, terminal) pairs touching the net (MOS/BJT split
    # per terminal; symmetric devices count once).
    counts: dict[str, int] = {}
    for name, dev in ir["devices"].items():
        kind = dev["kind"]
        nodes = dev.get("nodes", [])
        if kind == "mos":
            for n in nodes[:4]:
                counts[n] = counts.get(n, 0) + 1
        elif kind == "bjt":
            for n in nodes[:3]:
                counts[n] = counts.get(n, 0) + 1
        else:
            seen = set()
            for n in nodes:
                if n in seen:
                    continue
                seen.add(n)
                counts[n] = counts.get(n, 0) + 1
    pool = sorted(n for n, c in counts.items() if (not is_global_net(n)) and 2 <= c <= 12)
    if not pool:
        return None
    return pool[int(rng.integers(0, len(pool)))]


def sample_t4_target(ir: dict, rng: np.random.Generator) -> str | None:
    pool = sorted(ir["subckts"].keys())
    if not pool:
        return None
    return pool[int(rng.integers(0, len(pool)))]


def sample_t5_target(ir: dict, rng: np.random.Generator) -> str | None:
    pool = sorted(n for n, d in ir["devices"].items() if d["kind"] == "subckt_instance")
    if not pool:
        return None
    return pool[int(rng.integers(0, len(pool)))]


def sample_t6_target(ir: dict, rng: np.random.Generator) -> dict | None:
    """Pick a (mos/bjt device, terminal) such that the net at that terminal is
    non-global and degree ∈ [2, 12]. Returns dict with via_net for grading.
    v0.1: query device restricted to MOS/BJT; neighbors may be any kind.
    """
    counts: dict[str, int] = {}
    for d in ir["devices"].values():
        kind = d["kind"]
        nodes = d.get("nodes", [])
        if kind == "mos":
            for n in nodes[:4]:
                counts[n] = counts.get(n, 0) + 1
        elif kind == "bjt":
            for n in nodes[:3]:
                counts[n] = counts.get(n, 0) + 1
        else:
            for n in set(nodes):
                counts[n] = counts.get(n, 0) + 1

    pairs: list[tuple[str, str, str]] = []  # (device, terminal_tag, net)
    for name in sorted(ir["devices"]):
        d = ir["devices"][name]
        kind = d["kind"]
        if kind not in ("mos", "bjt"):
            continue
        tags = ASYM_TERMINAL_TAGS[kind]
        nodes = d.get("nodes", [])
        for i, tag in enumerate(tags):
            if i >= len(nodes):
                break
            n = nodes[i]
            if is_global_net(n):
                continue
            if 2 <= counts.get(n, 0) <= 12:
                pairs.append((name, tag, n))
    if not pairs:
        return None
    dev, term, net = pairs[int(rng.integers(0, len(pairs)))]
    return {"device": dev, "terminal": term, "via_net": net}


# ---------- prompt templates (per spec §3) ----------

INSTR_T1 = (
    "Given the netlist below, what are the parameters of device `{name}`? "
    "Return a JSON object whose keys are parameter names and whose values are "
    "their values exactly as they appear. Example: {{\"W\": \"2u\", \"L\": \"180n\"}}."
)
INSTR_T2A_MOS = (
    "Given the netlist below, list the nets connected to each terminal of "
    "device `{name}`. Return a JSON object with keys \"S\", \"D\", \"G\", \"B\"(does not imply pin order)."
)
INSTR_T2A_BJT = (
    "Given the netlist below, list the nets connected to each terminal of "
    "device `{name}`. Return a JSON object with keys \"B\", \"C\", \"E\"(does not imply pin order)."
)
INSTR_T2B = (
    "Given the netlist below, list the nets connected to each terminal of "
    "device `{name}`. Return a JSON object with keys \"n1\" and \"n2\", where "
    "\"n1\" is the first node listed in the device line."
)
INSTR_T3 = (
    "Given the netlist below, list all devices/pins connected to net `{net}`.\n\n"
    "Return JSON:\n"
    "{{\"node\": \"{net}\", \"incidents\": [...]}}\n\n"
    "Format:\n"
    "- MOSFET/BJT: use `<device>:<pin>` for each pin connected to `{net}`. "
    "MOS pins: S/B/D/G. BJT pins: B/C/E.(does not imply pin order)\n"
    "- R/C/L/diode/voltage-source/current-source: use `<device>` only.\n"
    "- If one MOSFET/BJT has multiple pins on `{net}`, include each pin separately.\n"
    "- Order does not matter.\n\n"
    "Example:\n"
    "{{\"node\": \"out\", \"incidents\": [\"M1:D\", \"M2:G\", \"R1\", \"C3\"]}}"

)
INSTR_T4 = (
    "Given the netlist below, list the formal ports of subckt `{name}` in the "
    "order they appear in its definition. Return a JSON object with a single "
    "key \"ports\" whose value is the ordered list. Example: "
    "{{\"ports\": [\"in\", \"out\", \"vdd\", \"vss\"]}}."
)
INSTR_T5 = (
    "Device `{name}` is an instance of subckt `{subckt}`. Given the netlist "
    "below, return a JSON object mapping each formal port of `{subckt}` to "
    "the actual net connected at that position. Example: "
    "{{\"in\": \"net3\", \"out\": \"net7\", \"vdd\": \"vdd\", \"vss\": \"vss\"}}."
)
INSTR_T6 = (
    "Given the netlist below, find all neighbor devices/pins connected directly to `{name}:{terminal}`.\n\n"
    "Return JSON in this format:\n"
    "{{\"device\": \"{name}\", \"terminal\": \"{terminal}\", \"neighbors\": [...]}}\n\n"
    "Neighbor format:\n"
    "- Directly connected means another device pin shares the same net as the queried pin.\n"
    "- MOSFET/BJT pins: use `<device>:<pin>` where the pin touches the shared net. "
    "MOS pins: S/D/B/G. BJT pins: B/E/C. (does not imply pin order)\n"
    "- Resistors, capacitors, inductors, diodes, voltage sources, and current sources: use `<device>` only.\n"
    "- Exclude `{name}:{terminal}` itself.\n"
    "- If one MOSFET/BJT touches the shared net through multiple pins, list each pin separately.\n\n"
    "Example:\n"
    "{{\"device\": \"M1\", \"terminal\": \"D\", \"neighbors\": [\"M2:G\", \"R1\"]}}"
)


def build_instruction(task: str, ir: dict, target: str) -> str:
    if task == "T1":
        return INSTR_T1.format(name=target)
    if task == "T2a":
        kind = ir["devices"][target]["kind"]
        return (INSTR_T2A_MOS if kind == "mos" else INSTR_T2A_BJT).format(name=target)
    if task == "T2b":
        return INSTR_T2B.format(name=target)
    if task == "T3":
        return INSTR_T3.format(net=target)
    if task == "T4":
        return INSTR_T4.format(name=target)
    if task == "T5":
        sname = ir["devices"][target]["subckt"]
        return INSTR_T5.format(name=target, subckt=sname)
    if task == "T6":
        return INSTR_T6.format(name=target["device"], terminal=target["terminal"])
    raise ValueError(task)


# ---------- generation driver ----------

TASK_SAMPLERS = {
    "T1": (sample_t1_target, expected_t1),
    "T2a": (sample_t2a_target, expected_t2a),
    "T2b": (sample_t2b_target, expected_t2b),
    "T3": (sample_t3_target, expected_t3),
    "T4": (sample_t4_target, expected_t4),
    "T5": (sample_t5_target, expected_t5),
    "T6": (sample_t6_target, expected_t6),
}

FLAT_TASKS = ("T1", "T2a", "T2b", "T3", "T6")
SUBCKT_TASKS = ("T4", "T5")


def write_case_dir(
    out_root: Path,
    source_id: str,
    source_path: Path,
    task: str,
    ir: dict,
    target,
    expected,
    instruction: str,
) -> Path:
    case_id = f"{source_id}__{task}__{SEED}"
    case_dir = out_root / case_id
    case_dir.mkdir(parents=True, exist_ok=True)

    # SPICE rendering: raw source text.
    spice_text = source_path.read_text(encoding="utf-8")
    (case_dir / "spice.sp").write_text(spice_text, encoding="utf-8")

    # PySpice rendering.
    pyspice_lines = ir_to_pyspice_lines(ir, title=source_id)
    (case_dir / "pyspice.py").write_text("\n".join(pyspice_lines) + "\n", encoding="utf-8")

    # IR rendering.
    (case_dir / "ir.json").write_text(json.dumps(ir, indent=2) + "\n", encoding="utf-8")

    # Manifest.
    manifest = {
        "case_id": case_id,
        "benchmark_version": "0.1.0",
        "family": "netlist_recognition",
        "task": task,
        "source_id": source_id,
        "source_path": str(source_path.relative_to(REPO)),
        "target": target,
        "instruction": instruction,
        "expected": expected,
        "seed": SEED,
    }
    (case_dir / "case.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return case_dir


def generate_for_source(
    entry: dict,
    out_root: Path,
    tasks: tuple[str, ...],
) -> tuple[list[str], list[tuple[str, str, str]]]:
    """Returns (case_ids_generated, skipped=[(task, source_id, reason)])."""
    source_path = REPO / entry["source_path"]
    source_id = entry["source_id"]
    ir = parse_netlist_file(source_path)

    generated: list[str] = []
    skipped: list[tuple[str, str, str]] = []
    for task in tasks:
        sampler, expecter = TASK_SAMPLERS[task]
        rng = make_rng(source_id, task)
        target = sampler(ir, rng)
        if target is None:
            skipped.append((task, source_id, "no_eligible_target"))
            continue
        expected = expecter(ir, target)
        instruction = build_instruction(task, ir, target)
        d = write_case_dir(out_root, source_id, source_path, task, ir, target, expected, instruction)
        generated.append(d.name)
    return generated, skipped


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--manifest", default="benchmark/Cases/v5_clean_recognition/source_manifest.json")
    ap.add_argument("--out-root", default="benchmark/Cases/v5_clean_recognition")
    ap.add_argument("--limit-flat", type=int, default=None, help="for pilot smoke check")
    ap.add_argument("--limit-subckt", type=int, default=None, help="for pilot smoke check")
    args = ap.parse_args()

    manifest = json.loads((REPO / args.manifest).read_text())
    out_root = REPO / args.out_root

    flat_cases_root = out_root / "flat" / "cases"
    sub_cases_root = out_root / "subckt" / "cases"
    flat_cases_root.mkdir(parents=True, exist_ok=True)
    sub_cases_root.mkdir(parents=True, exist_ok=True)

    all_generated: list[str] = []
    all_skipped: list[tuple[str, str, str]] = []

    flat_entries = manifest["flat"]["entries"]
    if args.limit_flat is not None:
        flat_entries = flat_entries[: args.limit_flat]
    sub_entries = manifest["subckt"]["entries"]
    if args.limit_subckt is not None:
        sub_entries = sub_entries[: args.limit_subckt]

    for entry in flat_entries:
        gen, skip = generate_for_source(entry, flat_cases_root, FLAT_TASKS)
        all_generated.extend(gen)
        all_skipped.extend(skip)
    print(f"[Phase 2] flat cases generated: {len(all_generated)}")

    sub_generated_before = len(all_generated)
    for entry in sub_entries:
        gen, skip = generate_for_source(entry, sub_cases_root, SUBCKT_TASKS)
        all_generated.extend(gen)
        all_skipped.extend(skip)
    print(f"[Phase 2] subckt cases generated: {len(all_generated) - sub_generated_before}")

    summary = {
        "spec": "docs/specs/netlist-recognition-tasks.md",
        "seed": SEED,
        "total_cases": len(all_generated),
        "flat_cases": sub_generated_before,
        "subckt_cases": len(all_generated) - sub_generated_before,
        "skipped": [
            {"task": t, "source_id": s, "reason": r} for (t, s, r) in all_skipped
        ],
    }
    (out_root / "generation_summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(f"[Phase 2] total cases: {len(all_generated)}; skipped: {len(all_skipped)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
