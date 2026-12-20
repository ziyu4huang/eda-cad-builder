# Task: cvdp_agentic_heavy_ddr4_controller_0009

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
The module defined in the RTL file `lowest_nr_identifier.sv` is not exhibiting the expected behavior during testing. Specifically, the `lowest_valid` signal is performing an operation on the same signal instance, whereas it should be operating on instances 0 and 1. Similarly, the `lowest_line[1]` signal is selecting between identical instances of the signal, when it should be distinguishing between instances 0 and 1. Additionally, the `comp3_low_line` signal is using a greater-than comparison when it should be using a less-than comparison. Please review this file and any related modules to verify their intended functionality, and update the implementation to ensure that the module behaves as expected under all operating conditions.
