# Task: cvdp_agentic_dma_xfer_engine_0001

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
Design a `dma_xfer_engine` module in SystemVerilog. Refer to the specification provided in `docs/specs.md` and ensure you understand its content. The specification details parameterization for transfer sizes (`DMA_B`, `DMA_HW`, `DMA_W`), a 10-bit control register (`cnt`, sizes, increment enables), and 32-bit addresses and data. It also describes the internal FSM states (IDLE, WB, TR) and the interface signals for both slave register access and master bus transactions. Implement byte, halfword, or word transfers with optional address incrementing for both source and destination. Provide complete RTL code that properly handles control-register reads and writes, requests and grants from the bus arbiter, data packing, and unpacking, and an internal buffer for read-before-write. The design must also be reset correctly and returned to IDLE once the transfer count is exhausted.
