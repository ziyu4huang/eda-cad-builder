# Task: cvdp_agentic_heavy_cva6_riscv_core_0013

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
The verification team has found the following subtle bugs in Instruction Scoreboard (`scoreboard.sv`) RTL:

1. **Incorrect Commit Pointer**  
   In case of incoming instructions, the pointer should be aligned to the number of entry instructions however it is incremented too far causing it to skip instructions and retiring them out of order. 

2. **Write-back not updating properly**  
   When a functional unit writes back (`wt_valid_i` + `trans_id_i`), the write‐back information is lost and never shows up at commit.

You’ll find:

  - The Scoreboard design is placed in `/code/core/scoreboard.sv`
  - Relevant packages for configurations in `/code/vendor/pulp-platform/common_cells/src/cf_math_pkg.sv` , `/code/core/include/config_pkg.sv`, `/code/core/include/cv64a6_imafdc_sv39_config_pkg.sv`,  `/code/core/include/riscv_pkg.sv`, `/code/core/include/ariane_pkg.sv`, `/code/core/include/build_config_pkg.sv`

Identify and fix the bugs in Instruction Scoreboard. Pay attention that the committing of instructions should be aligned with its acknowledgments and writeback should pass through the issue queues.
