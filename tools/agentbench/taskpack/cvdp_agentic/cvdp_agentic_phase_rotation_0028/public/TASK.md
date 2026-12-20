# Task: cvdp_agentic_phase_rotation_0028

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
I have a **cross_correlation** module that performs complex cross-correlation and energy computation over input I/Q data. This module handles the internal processing logic required for computing correlation with conjugate reference sequences.

Can you implement the top-level module **`detect_sequence`** by integrating the **cross_correlation** module at `detect_sequence.sv`?

The design should be fully parameterizable and support flexible configurations to adapt to different processing requirements. Additional glue logic must be implemented both before and after the instantiation of the **cross_correlation** module to handle input data preparation and output result processing.

Please refer to `docs/spec_detect_sequence.md` for design requirements and specifications.
