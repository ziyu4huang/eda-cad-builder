# Dataset Structure

## Atomic unit

The atomic unit is one problem bundle.

Each bundle should contain:

- `problem.md`
- `config.yaml`
- `testbench.v`

The default public release excludes `reference.v`.

## Example layout

```text
bundles/
├── L1_basic/        170 problems
├── L2_sequential/   148 problems
├── L3_module/       130 problems
├── L4_system/       117 problems
└── L5_ultimate/       3 problems
```

## Evaluated tiers used in the paper

The exported directory names preserve the source organization. The paper uses
an evaluated-tier assignment after final grading and merges L4 with the three
L5 stress tests for L4+ analysis. `evaluated_tiers.csv` binds each public
`bundle_relpath` to the paper tier:

```text
L1  233 problems
L2  134 problems
L3  106 problems
L4   92 problems
L5    3 problems
```

## Manifest and metadata

`dataset_manifest.csv` is the tabular index used by `croissant.json`. It has
one row per bundle and these columns:

- `problem_id`
- `level`
- `bundle_relpath`
- `included_files`
- `missing_required_files`
- `prompt_chars`
- `config_chars`

`evaluated_tiers.csv` has one row per bundle with `problem_id`,
`bundle_relpath`, `release_level`, `evaluated_level`,
`evaluated_level_numeric`, `evaluation_problem_id`, and `evaluation_title`.

`croissant.json` declares `dataset_manifest.csv` as the primary `RecordSet`
source, declares `evaluated_tiers.csv` as the paper-tier mapping `RecordSet`,
and declares the manifest, tier mapping, and primary bundle archive as
Croissant `FileObject` resources.
