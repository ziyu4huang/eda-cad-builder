# Task: cvdp_agentic_cipher_0001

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
Design a `cipher` module in SystemVerilog based on the specification provided in `docs/specs.md`. Ensure you fully understand its structure, including its Feistel-based encryption mechanism with an 8-round iterative transformation. The design should partition the 32-bit `data_in` into two 16-bit halves (`left` and `right`), apply a round function (`f_function`) to process the right half with a dynamically generated subkey, and XOR the result with the left half before swapping them. Implement a state machine with three states (`IDLE`, `ROUND`, `FINISH`) to control encryption flow, handling input data when `start` is asserted and signaling completion via the `done` output. Use a key schedule to generate unique round keys via bitwise rotation and XOR with the round index. Ensure synchronous operation with `clk` and asynchronous reset via `rst_n`. The final encrypted output should be correctly swapped and assigned to `data_out` at the end of all rounds. Implement proper reset handling, FSM state transitions, and ensure the module is synthesizable and optimized for hardware deployment. Refer to `docs/specs.md` for detailed implementation requirements, state transitions, and key schedule handling.
