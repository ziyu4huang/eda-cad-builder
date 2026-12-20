# Task: cvdp_agentic_sorter_0009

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
I have a `sorting_engine` module available in the `rtl` directory and its' specification in the `docs` directory. The existing sorting_engine module implements the sorting of an unsigned integer array using a parallel merge sort algorithm in 20 clock cycles.

Modify the code to reduce the latency to 17 clock cycles by merging FSM states that can be executed in parallel.

Make sure to follow the given constraints:
- The reset behavior and constraints of the existing `sorting_engine` module should still be valid.
- Retain the original module (`sorting_engine`) port list interface.
- Retain the behavior where sorting arranges the elements of the array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1.
