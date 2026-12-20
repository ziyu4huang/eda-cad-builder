# Task: cvdp_agentic_rgb_color_space_conversion_0001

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
Design a `rgb_color_space_hsv` module in SystemVerilog within a file `rgb_color_space_hsv.sv` at the location: `rtl/rgb_color_space_hsv.sv`. Refer to the specification provided in `docs/specification.md`. The specification details an algorithm overview for converting Red Green Blue (RGB) to Hue Saturation Value (HSV), the required module interface, internal architecture, and latency requirements. Generate the complete RTL code that implements the `rgb_color_space_hsv` module.
