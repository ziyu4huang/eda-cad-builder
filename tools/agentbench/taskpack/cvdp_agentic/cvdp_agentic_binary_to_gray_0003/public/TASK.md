# Task: cvdp_agentic_binary_to_gray_0003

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
Design a `binary_to_gray` module in SystemVerilog. Refer to the specification in `docs/specs.md`, which details a parameterized `WIDTH` for an N-bit binary-to-Gray code converter. The module should take an N-bit binary input and generate an N-bit Gray code output using a purely combinational approach. The design must follow the standard Gray code conversion rule where:

  - The most significant bit (`MSB`) remains unchanged.
  - Each subsequent bit is computed as the `XOR` of the current and previous binary bits.

**Requirements:**
  - Implement the next-state computation using a bitwise `XOR` operation.
  - Ensure a fully combinational design with no `clock` or `reset`.
  - The module should be parameterized to support different bit widths.
