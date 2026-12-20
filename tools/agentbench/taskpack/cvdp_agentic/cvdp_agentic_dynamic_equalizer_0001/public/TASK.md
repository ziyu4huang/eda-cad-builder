# Task: cvdp_agentic_dynamic_equalizer_0001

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

The problem statement below is the upstream prompt, verbatim. It was written for an agent that had
shell file-operation tools, so it speaks of absolute `/code/…` paths and of reading / writing files
directly; read those as paths relative to `public/` and deliver as described above.

## Problem statement (upstream prompt, verbatim)
Design a SystemVerilog `dynamic_equalizer` (in `rtl/dynamic_equalizer.sv`) module, using signed fixed-point notation Q2.13 for all data signals. Refer to the specification files located in the `docs/` directory. These files contain the definition of the dynamic equalizer’s structure, the specifications of its internal modules, and a description of common algorithms used for error calculation. Review the specifications carefully and implement the modules using the LMS (Least Mean Squares) algorithm. Since the internal modules of the `dynamic_equalizer` do not yet exist, you are required to develop them as well (should be defined within `rtl/error_calc.sv` and `rtl/coeff_update.sv`).
