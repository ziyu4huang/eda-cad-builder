# VeriScope — Public Dataset

Open benchmark dataset for first-pass Verilog coding.
NeurIPS 2026 Datasets and Benchmarks release.

## Public access

- Dataset: https://doi.org/10.7910/DVN/IZOTLO
- Code and reproduction instructions: https://github.com/zwpride/VeriScope

## Dataset summary

- domain: Verilog / RTL generation
- unit of release: task bundle
- target setting: first-pass code generation from natural-language task briefs
- size: 568 problems across five difficulty levels

## Dataset structure

Each example is a task bundle containing:

- `problem.md` — functional description, interface, representative I/O examples
- `config.yaml` — interface metadata (module name, ports, widths, timeouts)
- `testbench.v` — benchmark-side execution harness

The default public release excludes `reference.v`. The reference RTL is
treated as a benchmark-side validation anchor rather than as part of the
default evaluation package.

Directory tree (when the archives are unpacked):

```text
bundles/
├── L1_basic/        170 problems
├── L2_sequential/   148 problems
├── L3_module/       130 problems
├── L4_system/       117 problems
└── L5_ultimate/       3 problems
```

The paper reports an evaluated-tier assignment rather than the source-directory
split above: `L1=233`, `L2=134`, `L3=106`, `L4=92`, and `L5=3`. The file
`evaluated_tiers.csv` maps every public bundle path to the evaluated tier used
in the paper tables and figures.

## Archives provided

Dataverse imposes a 1000-file-per-dataset limit, so the benchmark is
distributed as compressed archives rather than 1704 individual files:

- `VeriScope-bundles-v1.0.tar.gz` — **primary download**. Entire benchmark
  (568 problems, 1704 files) in a single 700 KB archive. Extract with
  `tar -xzf VeriScope-bundles-v1.0.tar.gz` to recreate the `bundles/`
  tree shown above.
- `L1_basic.tar.gz`, `L2_sequential.tar.gz`, `L3_module.tar.gz`,
  `L4_system.tar.gz`, `L5_ultimate.tar.gz` — optional per-level splits
  for reviewers interested in only one difficulty tier.

## Supported uses

- evaluation of Verilog code generation models
- evaluation of first-pass hardware coding agents
- analysis of functional correctness vs. structural quality

## Out-of-scope uses

- production sign-off
- security certification
- claims of complete training-data decontamination

## Dataset creation

The benchmark is built from a curated Verilog seed corpus and
standardized into reusable problem bundles with benchmark-side
validation harnesses. Public task briefs are rewritten and packaged
rather than copied verbatim from source material.

## Evaluation code

The companion evaluation harness, scoring logic, and reproduction
instructions are available at https://github.com/zwpride/VeriScope.

## Licensing

Benchmark bundles are distributed under **CC BY 4.0**. Third-party source
material used during benchmark construction is not redistributed
verbatim here and remains under its original terms.

## Additional metadata

- `croissant.json` — Croissant machine-readable metadata with Core fields,
  file/resource descriptions, manifest-backed record schema, and minimal
  RAI/provenance fields required for NeurIPS E&D review
- `RAI.md` — responsible release notes
- `DATASET_STRUCTURE.md` — dataset layout notes
- `evaluated_tiers.csv` — mapping from public bundle paths to paper tiers
- `LICENSE.md` — dataset license note
