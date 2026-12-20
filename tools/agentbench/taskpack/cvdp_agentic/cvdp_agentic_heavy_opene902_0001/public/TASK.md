# Task: cvdp_agentic_heavy_opene902_0001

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
The verification team has discovered that our `cr_iahbl_top` module—which arbitrates between instruction and data busses and drives a single AHB-Lite master interface—is completely deadlocked. Although requests arrive correctly, no transfers ever complete: arbitration never grants, address/write operations are ignored, size and protection fields aren’t propagated, and read data never returns to the requester.

You’ll find:

- The top-level RTL in `/code/E902_RTL_FACTORY/gen_rtl/biu/rtl/cr_iahbl_top.v`.

- The instantiations verilog modules are found in the same folder as the top.

Identify and fix the bug in the `biu` module present in `/code/E902_RTL_FACTORY/gen_rtl/biu`
