# Task: cvdp_agentic_heavy_cheriot-ibex_0007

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
In a configuration using RV32E, certain load instructions targeting destination registers appear to execute without triggering any exceptions, even when the destination register should be invalid under the ISA constraints. This suggests that the instruction may be incorrectly accepted during decoding.

For example, an instruction that attempts to load into register `x13` under RV32E executes without error. No illegal instruction trap is observed, even though `x13` is typically outside the valid register range for this configuration.

## Expected Behavior

Instructions using invalid destination registers in RV32E should not be allowed to execute and must raise an illegal instruction exception.

## Steps to Reproduce the Issue

1. Use a core configuration with RV32E enabled.
2. Execute a load instruction targeting a higher-numbered destination register (e.g., `x13`).
3. Observe that no exception is raised and the instruction proceeds as if valid.
