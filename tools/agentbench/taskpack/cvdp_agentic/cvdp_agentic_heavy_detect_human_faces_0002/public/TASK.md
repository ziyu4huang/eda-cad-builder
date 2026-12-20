# Task: cvdp_agentic_heavy_detect_human_faces_0002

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
The top-level module located at `/code/hardware/peripheral/camera/dvi_encoder.v` instantiates the `encode` module, which is not implemented in the project.

The `encode` module implements TMDS 8b/10b encoding by converting 8-bit pixel data into 10-bit symbols with minimized transitions and controlled disparity. It supports control token insertion based on sync signals when the data enable is low. The module uses a two-stage encoding process with pipelined decision logic and maintains a running disparity counter for DC balance.

Develop the Verilog RTL implementation of the `encode` module according to the specifications in Docs/spec_encode.md and the way the module is instantiated in the design
