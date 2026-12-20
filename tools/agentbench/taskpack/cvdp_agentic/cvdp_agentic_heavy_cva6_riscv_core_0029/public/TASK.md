# Task: cvdp_agentic_heavy_cva6_riscv_core_0029

## Deliverable contract (read first)

This directory (`public/`) is the task's starting state. It mirrors the upstream `/code` working
directory: every starting file sits at its original relative path under that directory.

* Put the files you **create or modify** under `solution/`, keeping the same relative path they have,
  or should have, under `public/` — i.e. the part after `/code/` in the problem statement.
  Example: upstream `/code/rtl/top.sv` → `solution/rtl/top.sv`.
* Deliver only new or modified files, not unchanged starting files. A file in `solution/` with the same
  relative path as a starting file replaces it; any other file is added next to the starting files.
* Nothing else is graded: the evaluation compiles the upstream source list and runs the upstream
  test harness on (starting files + your `solution/`).
* `public/` carries a subset of the upstream repository: the files on the harness compile list (with
  their include files), the files the task asks you to change, and the paths the problem statement
  names. Other repository files are not included.

The problem statement below is the upstream prompt, verbatim. It was written for an agent that had
shell file-operation tools, so it speaks of absolute `/code/…` paths and of reading / writing files
directly; read those as paths relative to `public/` and deliver as described above.

## Problem statement (upstream prompt, verbatim)
The verification team has identified the following failures relevant to mis-predict handling block in our Branch Unit (`branch_unit.sv`) RTL:

1. **Compressed Next-PC Calculation**
   For compressed instructions, if the initial pc address is `0x80000000` the next pc should be `0x80000002` but instead the RTL returned `0x80000004`.

2. **Control-Flow Type Persistence**
   When a branch valid goes back from active to non-active, the resolved_branch's `cf_type` should *remain* at the last prediction (`Branch` or `JumpR`). Instead, the RTL resets it to `NoCF`, losing the previous cf\_type.

3. **JALR Target & Mispredict Handling**
   On a JALR operation:

   * The RTL is calculating incorrect target address, failing to clear the LSB.
   * The mispredict flag is wrong.
   * **cf\_type** is not `JunpR`.

You’ll find:

  - The Branch Unit design is placed in `/code/core/branch_unit.sv`
  - Relevant packages for configurations in `/code/vendor/pulp-platform/common_cells/src/cf_math_pkg.sv` , `/code/core/include/config_pkg.sv`, `/code/core/include/cv64a6_imafdc_sv39_config_pkg.sv`,  `/code/core/include/riscv_pkg.sv`, `/code/core/include/ariane_pkg.sv`, `/code/core/include/build_config_pkg.sv`


Your task is to identify and fix these corner-case bugs in the Branch Unit.
