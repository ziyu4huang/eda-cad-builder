#!/usr/bin/env python3
"""dump_v2_prompts.py — emit a markdown inspection of every v2 family prompt.

Reads instruction templates directly from the v2 generator scripts and renders
one real case per family through the actual runner prompt builders, so the
output is byte-for-byte what the model sees at runtime.

Output: <repo>/prompts_v2_inspection.md
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "scripts"))

# Runner prompt builders (same ones run_netbench.py uses)
from run_all_families import _build_case_prompt
from run_openai_api_on_cases import load_case
import run_recognition_on_cases as RR

# Generator template sources
import parameter_edit_rules as PER
import device_task_rules as DTR
import device_replace_rules as DRR
import connectivity_task_rules as CTR
import generate_rename_propagation_cases as RPC
import generate_subckt_inline_expand_cases as SIEC
import generate_subckt_port_swap_cases as SPSC
import generate_equivalence_judgment_cases as EJC
import generate_recognition_cases as REC

V2_EDIT = REPO / "benchmark/Cases/v2_edit_raw"
V2_REC = REPO / "benchmark/Cases/v2_recognition_raw"


def _rules_to_pairs(rules: list[dict]) -> list[tuple[str, list[str]]]:
    return [(r["rule_id"], r["instruction_templates"]) for r in rules]


# family_name -> (source_path_for_doc, source_symbol, [(rule_id_or_None, [template, ...]), ...])
FAMILY_TEMPLATES: dict[str, tuple[str, str, list[tuple[str | None, list[str]]]]] = {
    "parameter_edit": (
        "scripts/parameter_edit_rules.py",
        "PARAMETER_EDIT_RULES",
        _rules_to_pairs(PER.PARAMETER_EDIT_RULES),
    ),
    "device_add": (
        "scripts/device_task_rules.py",
        "DEVICE_ADD_RULES",
        _rules_to_pairs(DTR.DEVICE_ADD_RULES),
    ),
    "device_remove": (
        "scripts/device_task_rules.py",
        "DEVICE_REMOVE_RULE",
        [(DTR.DEVICE_REMOVE_RULE["rule_id"], DTR.DEVICE_REMOVE_RULE["instruction_templates"])],
    ),
    "device_replace": (
        "scripts/device_replace_rules.py",
        "TWO_TERMINAL_REPLACEMENT_RULES + MOS_REPLACEMENT_RULE",
        _rules_to_pairs(DRR.TWO_TERMINAL_REPLACEMENT_RULES) + [
            (DRR.MOS_REPLACEMENT_RULE["rule_id"], DRR.MOS_REPLACEMENT_RULE["instruction_templates"])
        ],
    ),
    "connectivity_edit": (
        "scripts/connectivity_task_rules.py",
        "CONNECTIVITY_EDIT_RULES",
        _rules_to_pairs(CTR.CONNECTIVITY_EDIT_RULES),
    ),
    "rename_propagation": (
        "scripts/generate_rename_propagation_cases.py",
        "INSTRUCTION_TEMPLATES",
        [(None, list(RPC.INSTRUCTION_TEMPLATES))],
    ),
    "subckt_inline_expand": (
        "scripts/generate_subckt_inline_expand_cases.py",
        "INSTRUCTION_TEMPLATES",
        [(None, list(SIEC.INSTRUCTION_TEMPLATES))],
    ),
    "subckt_port_swap": (
        "scripts/generate_subckt_port_swap_cases.py",
        "INSTRUCTION_TEMPLATES",
        [(None, list(SPSC.INSTRUCTION_TEMPLATES))],
    ),
    "equivalence_judgment_mixed": (
        "scripts/generate_equivalence_judgment_cases.py",
        "PROMPT_TEMPLATES",
        [(None, list(EJC.PROMPT_TEMPLATES))],
    ),
}

COMPOUND_FAMILIES = {
    "basic_compound_edit_sequence_3step",
    "basic_compound_edit_sequence_6step",
    "basic_compound_edit_sequence_9step",
    "basic_compound_edit_sequence_12step",
    "basic_compound_edit_sequence_15step",
    "subckt_internal_compound_3step",
    "subckt_internal_compound_6step",
    "subckt_internal_compound_9step",
}

# (display_key, display_name, recognition_subdir, template_string, ir_kind_filter_or_None)
RECOGNITION_TASKS: list[tuple[str, str, str, str, str | None]] = [
    ("T1",     "device_parameter",                       "flat",   REC.INSTR_T1,      None),
    ("T2a_mos","semantic_terminal_connectivity (MOS)",   "flat",   REC.INSTR_T2A_MOS, "mos"),
    ("T2a_bjt","semantic_terminal_connectivity (BJT)",   "flat",   REC.INSTR_T2A_BJT, "bjt"),
    ("T2b",    "ordered_terminal_connectivity",          "flat",   REC.INSTR_T2B,     None),
    ("T3",     "node_incidence",                         "flat",   REC.INSTR_T3,      None),
    ("T4",     "subckt_port_list",                       "subckt", REC.INSTR_T4,      None),
    ("T5",     "instance_port_mapping",                  "subckt", REC.INSTR_T5,      None),
    ("T6",     "terminal_neighbor_incidence",            "flat",   REC.INSTR_T6,      None),
]


def pick_first_case(family_dir: Path) -> Path:
    cases = sorted((family_dir / "cases").rglob("case.json"))
    if not cases:
        raise FileNotFoundError(f"no cases under {family_dir}")
    return cases[0]


def render_edit_prompt(case_json: Path) -> tuple[str, str]:
    case = load_case(case_json)
    system, user, _ext, _ck = _build_case_prompt(case, strip_hint_comments=True, representation="spice")
    return system, user


def render_recognition_prompt(case_json: Path) -> tuple[str, str]:
    case = json.loads(case_json.read_text(encoding="utf-8"))
    user = RR.render_user_prompt(case_json.parent, case, representation="spice")
    return RR.SYSTEM_PROMPT, user


def emit_edit_family(out: list[str], family: str, family_dir: Path) -> None:
    out.append(f"\n## Family: `{family}`\n")
    if family in COMPOUND_FAMILIES:
        out.append(
            "**Type**: compound — instructions are composed by concatenating single-step "
            "instructions drawn from the step library (`parameter_edit`, `device_add`, "
            "`device_remove`, `connectivity_edit`, `device_replace`, `rename_propagation`). "
            "Variants not enumerated here; see single-step family sections above.\n"
        )
    elif family in FAMILY_TEMPLATES:
        src_path, src_var, rule_templates = FAMILY_TEMPLATES[family]
        n_total = sum(len(t) for _, t in rule_templates)
        out.append(
            f"**Template source**: `{src_path}` → `{src_var}` "
            f"— {n_total} instruction variant(s) across {len(rule_templates)} rule(s)\n"
        )
        out.append("\n### Instruction template variants\n")
        for rule_id, tmpls in rule_templates:
            header = f"`{rule_id}`" if rule_id else "(no rule_id)"
            out.append(f"\n- **{header}** — {len(tmpls)} variant(s):")
            for i, t in enumerate(tmpls, 1):
                out.append(f"  {i}. `{t}`")
        out.append("")
    else:
        out.append("_(no template-source mapping recorded; rendered example only)_\n")

    case_json = pick_first_case(family_dir)
    system, user = render_edit_prompt(case_json)
    out.append(f"\n### Full prompt example — `{case_json.parent.name}`\n")
    out.append("**SYSTEM:**")
    out.append("```")
    out.append(system.rstrip())
    out.append("```")
    out.append("**USER:**")
    out.append("```")
    out.append(user.rstrip())
    out.append("```")


def find_recognition_case(subdir: str, task: str, kind: str | None) -> Path | None:
    base = V2_REC / subdir / "cases"
    if not base.exists():
        return None
    for cd in sorted(base.iterdir()):
        if not cd.is_dir():
            continue
        cj = cd / "case.json"
        if not cj.exists():
            continue
        d = json.loads(cj.read_text(encoding="utf-8"))
        if d.get("task") != task:
            continue
        if kind is not None:
            ir_p = cd / "ir.json"
            if not ir_p.exists():
                continue
            ir = json.loads(ir_p.read_text(encoding="utf-8"))
            tgt = d.get("target")
            tgt_kind = ir.get("devices", {}).get(tgt, {}).get("kind")
            if tgt_kind != kind:
                continue
        return cj
    return None


def emit_recognition_task(
    out: list[str], task_key: str, display_name: str, subdir: str,
    template: str, kind: str | None,
) -> None:
    base_task = "T2a" if task_key.startswith("T2a") else task_key
    out.append(f"\n## Recognition: `{task_key}` — {display_name}\n")
    sym = f"INSTR_{task_key.upper()}"
    out.append(f"**Template source**: `scripts/generate_recognition_cases.py` → `{sym}`\n")
    out.append("\n### Instruction template")
    out.append("```")
    out.append(template)
    out.append("```")

    cj = find_recognition_case(subdir, base_task, kind)
    if cj is None:
        out.append(f"\n_(no matching case found in v2 under `{subdir}/` task={base_task} kind={kind})_\n")
        return
    system, user = render_recognition_prompt(cj)
    out.append(f"\n### Full prompt example — `{cj.parent.name}`\n")
    out.append("**SYSTEM:**")
    out.append("```")
    out.append(system.rstrip())
    out.append("```")
    out.append("**USER:**")
    out.append("```")
    out.append(user.rstrip())
    out.append("```")


def main() -> None:
    out: list[str] = [
        "# NetlistBench v2 Prompt Inspection",
        "",
        "_Auto-generated by `scripts/dump_v2_prompts.py`. Instruction template variants "
        "come from the v2 generator scripts; full prompt examples are rendered through "
        "the same prompt builders the runner uses (`run_all_families._build_case_prompt` "
        "for edit/judgment; `run_recognition_on_cases.render_user_prompt` + `SYSTEM_PROMPT` "
        "for recognition)._",
        "",
        "# Edit & Judgment families",
    ]

    fam_dirs = sorted(d for d in V2_EDIT.iterdir() if d.is_dir() and not d.name.startswith("_"))
    for fd in fam_dirs:
        emit_edit_family(out, fd.name, fd)

    out.append("")
    out.append("# Recognition tasks")
    for tkey, dname, subdir, tmpl, kind in RECOGNITION_TASKS:
        emit_recognition_task(out, tkey, dname, subdir, tmpl, kind)

    out_path = REPO / "prompts_v2_inspection.md"
    out_path.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"Wrote {out_path} ({out_path.stat().st_size} bytes, {len(fam_dirs)} edit/judgment families + {len(RECOGNITION_TASKS)} recognition variants)")


if __name__ == "__main__":
    main()
