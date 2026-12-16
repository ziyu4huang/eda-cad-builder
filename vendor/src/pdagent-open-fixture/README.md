---
license: other
license_name: mixed-open-source
pretty_name: PDAgent-Bench (Open)
tags:
  - eda
  - chip-design
  - physical-design
  - vlsi
  - static-timing-analysis
  - macro-placement
  - openroad
  - agent-benchmark
size_categories:
  - n<1K
---

# PDAgent-Bench (Open)

A benchmark suite for evaluating LLM agents on **VLSI backend physical design**.
It combines two kinds of evaluation that stress different capabilities:

| Part | Kind | Tasks | Graded by |
|---|---|---:|---|
| `basic/` | Knowledge QA | 90 | Rubric, 10 pts |
| `root-opti/` | Root-cause / optimization QA | 21 | Rubric, 10 pts |
| `report/` | Multimodal report interpretation | 11 | Rubric, 10 pts |
| `sta/` | Timing QA, short-form | 11 | String match |
| `PlaceReasoner-Bench/` | **Full-flow task** | 16 | Post-route PPA |
| **Total** | | **133 QA + 16 flow** | |

The four QA sets ask a model to *answer*; PlaceReasoner-Bench asks it to
*run a flow and produce a layout*.

## PlaceReasoner-Bench — the full-flow task

`PlaceReasoner-Bench/` is **not a question-answering set**. It is a **full-flow
task**: an end-to-end macro-placement benchmark in which a method consumes real
design collateral (gate-level netlist, LEF, LIB, SDC, floorplan DEF) and emits
macro coordinates and orientations, after which the **complete downstream
physical-design flow is executed** — standard-cell placement, CTS, routing and
timing repair — and the result is scored on **post-route PPA** rather than on
text.

Eight open-source designs are each evaluated at 60% core utilization under two
core aspect ratios (1:1 and 2:1), giving **16 placement tasks**:

| Design | Top module | #Macros | #Clusters | Clk (ns) |
|---|---|---:|---:|---:|
| ariane133 | `ariane` | 133 | 14 | 4.0 |
| ariane81 | `ariane` | 81 | 8 | 4.0 |
| bp_be | `bp_be_top` | 10 | 3 | 2.6 |
| bp_fe | `bp_fe_top` | 11 | 4 | 1.8 |
| ethernet | `eth_top` | 64 | 2 | 8.0 |
| swerv_wrapper | `swerv_wrapper` | 28 | 3 | 2.0 |
| vga_lcd | `vga_enh_top` | 62 | 12 | 2.0 |
| VeriGPU | `gpu_card` | 12 | 1 | 1.2 |
| **Total** | | **401** | **47** | |

Everything downstream of macro placement is held identical across methods, so
post-route differences are attributable to macro placement alone. The flow is
fully reproducible with open tools only (Yosys + OpenROAD, Nangate45, FakeRAM
2.0) — no commercial tools or proprietary PDKs.

See `PlaceReasoner-Bench/README.md` for per-design layout, file conventions and
provenance. Mirrored from
[`fenggev566/PlaceReasoner-Bench`](https://huggingface.co/datasets/fenggev566/PlaceReasoner-Bench);
used by [**OpenLayout**](https://github.com/fenggev56/OpenLayout), a multi-agent
physical-design flow on OpenROAD.

## The QA benchmarks

### `basic/` — 90 questions
Physical design fundamentals: floorplanning, placement, CTS, routing, timing,
power, DRC/antenna. Difficulty: 28 easy / 35 medium / 27 hard. Each item has an
`original_question`, a `rewritten_question` (the one to ask), a structured
`ground_truth_summary`, and a 10-point `evaluation_rubric`.

### `root-opti/` — 21 questions
Root-cause diagnosis and optimization: given a symptom from a real flow, explain
the cause and the fix. Difficulty: 8 easy / 9 medium / 4 hard.

### `report/` — 11 questions (multimodal)
Interpretation of real EDA tool reports (Innovus, ICC2). **Each item carries one
or more attachments in `report/images/`, which are PDFs, not raster images** —
rasterize them before feeding a vision model. Note that `RPT8`, `RPT9` and
`RPT10` all reference the same multi-page file `Report_images08-10.pdf`.

### `sta/` — 11 questions (multimodal)
Short-form static timing analysis. Unlike the other three, `sta` is graded by
string comparison, not a rubric: `verification_type` is `exact_match` (7),
`match` (3) or `any_match` (1), and some items carry an `options` /
`accepted_answers` list. 7 of 11 items reference a PNG in `sta/images/`.

## Layout

```
PDAgent-Bench_open/
├── basic/basic_benchmark.json
├── root-opti/root_cause_benchmark.json
├── report/
│   ├── report_bench.json
│   └── images/                 Report_images01..11.pdf  (PDF attachments)
├── sta/
│   ├── sta_benchmark.json
│   └── images/                 TC092..TC095, TC099..TC101 (.png)
└── PlaceReasoner-Bench/        full-flow macro-placement task
    ├── README.md
    └── <design>/               .v, constraint.sdc, lef/, lib/, def/, *_macro_clusters.txt
```

Image references inside the JSON are **relative to the JSON file's own
directory** (e.g. `"images/TC099.png"`), so the suite works wherever it is
unpacked.

### JSON schema caveat

`basic_benchmark.json` is a list of 81 elements but contains **90 questions**:
80 elements wrap a single question under the key `benchmark`, while the last
element wraps a list of ten (Q81–Q90) under the key `benchmarks` (plural). The
other three files are uniform. Parse defensively:

```python
import json

def load(path):
    out = []
    for el in json.load(open(path, encoding="utf-8")):
        if isinstance(el, dict) and set(el) == {"benchmark"}:
            out.append(el["benchmark"])
        elif isinstance(el, dict) and set(el) == {"benchmarks"}:
            out.extend(el["benchmarks"])
        else:
            out.append(el)          # sta/ stores questions bare
    return out
```

## Usage

```bash
pip install huggingface_hub

# everything (~600 MB, dominated by the full-flow collateral)
hf download fenggev566/PDAgent-Bench_open --repo-type dataset --local-dir PDAgent-Bench_open

# just the QA sets (~2 MB)
hf download fenggev566/PDAgent-Bench_open --repo-type dataset \
  --exclude "PlaceReasoner-Bench/*" --local-dir PDAgent-Bench_open

# a single full-flow design
hf download fenggev566/PDAgent-Bench_open --repo-type dataset \
  --include "PlaceReasoner-Bench/bp_fe/*" --local-dir PDAgent-Bench_open
```

## Licensing

Mixed. The QA benchmarks are original to this repository. The full-flow
collateral in `PlaceReasoner-Bench/` derives from the open-source
MacroPlacement testcases, the Nangate45 open cell library and FakeRAM 2.0, each
carrying its own upstream terms — which is why this repo is tagged `other`
rather than a single SPDX identifier. Consult the respective upstream projects
before redistribution.
