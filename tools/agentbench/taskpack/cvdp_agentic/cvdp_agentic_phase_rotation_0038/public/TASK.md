# Task: cvdp_agentic_phase_rotation_0038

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
Design a SystemVerilog module named `control_fsm` that implements a five-state finite state machine (FSM) for managing the data and processing control flow of a signal processing system. The FSM operates based on various input signals such as enable, valid flags, failure detection, and timeout counters.

The design includes:

**Five-State FSM**:  
Define a sequential FSM with five operational states:
- `PROC_CONTROL_CAPTURE_ST`
- `PROC_DATA_CAPTURE_ST`
- `PROC_CALC_START_ST`
- `PROC_CALC_ST`
- `PROC_WAIT_ST`

State transitions must be based on a combination of control enable signals, counter values, and processing result flags.

**Asynchronous Reset and Clocking**:  
Implement the FSM driven by a rising edge clock and an asynchronous active-low reset (`rst_async_n`).

**Counter-Driven Logic**:  
Integrate two counters:
- A general-purpose counter that governs data capture and calculation phases.
- A timeout counter that tracks processing wait periods.

**Output Control Logic**:  
The outputs must be derived using combinational logic based on the current FSM state. 

For further details, refer to the specification in `docs/proc_fsm_spec.md`.
