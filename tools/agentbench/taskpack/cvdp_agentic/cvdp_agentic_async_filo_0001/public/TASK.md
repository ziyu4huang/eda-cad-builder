# Task: cvdp_agentic_async_filo_0001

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
Create an `async_filo` module in SystemVerilog to implement a First-In-Last-Out (FILO) memory buffer with asynchronous read and write clock domains. Refer to the specification in `docs/spec.md`, which details the design requirements.

### The module must:

  - Support independent read and write clocks (r_clk and w_clk)
  - Be parameterized for data width and depth
  - Handle push and pop operations in a FILO manner
  - Safely synchronize read and write pointers across clock domains using Gray coding
  - Generate status flags:
    - `w_full`: asserted when the FILO is full from the write domain
    - `r_empty`: asserted when the FILO is empty from the read domain
