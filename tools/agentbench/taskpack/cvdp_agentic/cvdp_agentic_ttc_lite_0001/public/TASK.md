# Task: cvdp_agentic_ttc_lite_0001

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
Design a `ttc_counter_lite` module in SystemVerilog within a file ttc_counter_lite.sv at the location:rtl/ttc_counter_lite.sv Refer to the specification provided in `docs/specification.md` and ensure you understand its content. The specification describes the functionality of a lightweight timer counter with optional interrupt support and configurable modes. It includes a description of the register interface, internal behavior, timing characteristics, and how the counter behaves in different configurations.

Generate the complete RTL code that implements the `ttc_counter_lite` module as described in the specification. The design must include:
- A 16-bit up counter  
- Configurable match and reload values  
- Support for interval and single-shot operation modes  
- Programmable prescaler
- An interrupt output that asserts when the counter reaches the match value and interrupt_enable is set  
- Read/write access to registers via a simplified AXI-like register interface
