# Task: cvdp_agentic_heavy_verilog_pcie_0004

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
The top-level module located at `/code/example/common/rtl/example_core_pcie.v`, instantiates the `pulse_merge` module, which is not implemented in the project.

The `pulse_merge` module should perform a pulse merging operation — it receives multiple pulse signals as input and generates an output signal that remains active for a number of cycles equal to the total number of input pulses received.

Based on the documentation provided in `/code/docs/spec_pulse_merge.md` and the way the module is instantiated in the design, develop the Verilog RTL implementation of the `pulse_merge` module.
