# Task: cvdp_agentic_byte_enable_ram_0002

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
Design a `custom_byte_enable_ram` module in SystemVerilog. Refer to the specification provided in `docs/specs.md` and ensure you understand its content. The specification details parameterization (XLEN=32, LINES=8192), dual-port RAM operation with independent address, enable ,  byte-enable, data signals, synchronous input registration, and initial RAM reset. It also specifies conflict resolution rules when both ports access the same address—updating each byte according to its respective byte-enable signal with port A taking precedence over port B. Generate complete RTL code that implements the `custom_byte_enable_ram` module with proper handling of simultaneous writes and correct data output for both ports.
