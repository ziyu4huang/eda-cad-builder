# Task: cvdp_agentic_heavy_learn_fpga_0004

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
The verification team has identified incorrect immediate value generation in the `NrvDecoder` module, which is responsible for calculating instruction offsets and constants across all instruction types (`B`, `I`, `S`, `J`, `U`).
During comprehensive immediate value testing, the data appearing at the decoder output does not match expected values for any instruction type.

Specifically:

* Branch offsets are doubled (e.g., `+8` becomes `+16`)
* Load/store addresses are miscalculated
* Jump targets are incorrect
* Upper immediates are shifted

These issues occur despite valid instruction encodings and proper control signal assertions, and are reproducible across all immediate types and value ranges. The failure compromises CPU execution correctness for both control flow and data operations.

You’ll find the RTL implementation in `FemtoRV/RTL/Attic/mini_decoder.v`
Identify and fix the bug in the immediate calculation logic for all instruction types.
