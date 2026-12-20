# Task: cvdp_agentic_heavy_axi4_lite_0002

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
The top-level module located at `rtl/axi_ram_wr_rd_if.sv` instantiates the `axi_ram_rd_if` module, which is not implemented in the project.
The `axi_ram_rd_if` module should implement an AXI  read interface with configurable data and address widths. It must support FIXED, INCR, and WRAP burst types, as well as narrow read operations. 
Develop the Verilog RTL implementation of the `axi_ram_rd_if` module according to the specifications in `docs/spec_axi_ram_rd_if.md` and the way the module is instantiated in the design
