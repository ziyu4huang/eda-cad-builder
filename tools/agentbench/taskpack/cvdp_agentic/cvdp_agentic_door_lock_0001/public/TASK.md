# Task: cvdp_agentic_door_lock_0001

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
Design a `door_lock` module in SystemVerilog within a file `door_lock.sv` at the location: `rtl/door_lock.sv`. Refer to the specification provided in `docs/specification.md` and ensure you understand its content. The specification details the functional behavior of the door lock system, including user authentication, password storage, incorrect attempt handling, and administrative override features. It provides an overview of the required FSM, state transitions, module interface, and timing requirements. Generate the complete RTL code that implements the `door_lock` module, ensuring that it follows the expected FSM behavior for user authentication and password verification.
