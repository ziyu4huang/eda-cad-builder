# Task: cvdp_agentic_heavy_cva6_riscv_core_0005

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
Modify the `multiplier` module to include carry-less multiplication variants (CLMUL, CLMULH and CLMULR) from RISCV Bit Manipulation Extension (The specification is available in `/code/docs/riscv-isa/bitmanip.md`). Some important things to note:
1. The code consisting of bit-manipulation logic should be wrapped around a conditional check `RVB` which can be accessed as `CVA6Cfg.RVB`
2. The `CLMUL`, `CLMULH` and `CLMULR` op-codes are already added in `/code/core/include/ariane_pkg` in the `fu_op` enum to use. 
3. For CLMULH and CLMULR, you need to generate reversed versions of XLEN‑wide inputs.
4. The CLMUL variants output should be pipelined.
5. Don't forget to add the operations in mux selections of result and valid with other operations.
