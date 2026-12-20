# Task: cvdp_agentic_event_scheduler_0001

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
Design an `event_scheduler` module in SystemVerilog. Refer to the specification provided in `docs/specs.md` and ensure you understand its content. The specification details parameterization (MAX_EVENTS=16, TIMESTAMP_WIDTH=16, PRIORITY_WIDTH=4, TIME_INCREMENT=10 ns), dynamic event addition and cancellation with error signaling, and event triggering based on `current_time`. Use temporary arrays for atomic state updates and select eligible events with the highest priority when multiple events are pending. Generate complete RTL code that implements the event scheduler with proper handling of add, cancel, and trigger operations. The design must include state update mechanisms to ensure operation and error-checking logic to validate event addition and cancellation requests.
