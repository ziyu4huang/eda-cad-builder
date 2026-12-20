# Task: cvdp_agentic_heavy_edma_0001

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
The verification team has reported that the current implementation of the EDMA engine contains issues related to how source and destination addresses are updated during transfers. Specifically, the datapath is incorrectly using the wrong portions of the `stride_reg` to increment `srcaddr` and `dstaddr`.

You’ll find:

- The top-level EDMA integration in `/code/src/edma.v`
- The datapath implementation in `/code/src/edma_dp.v`
- Supporting modules like `packet2emesh.v, emesh2packet.v` under `/code/src/`

Task:
- Review the `edma_dp.v` module and identify logic bugs affecting address computation.
- `srcaddr` should increment using the lower 16 bits of `stride_reg`.
- `dstaddr` should increment using the upper 16 bits of `stride_reg`.
- The current implementation mishandles sign extension, leading to incorrect memory accesses.

Could you look at the datapath RTL and identify a logic bug that causes a functional mismatch in the above scenarios?
Implement a fix to the RTL.
