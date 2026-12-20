# Task: cvdp_agentic_heavy_i2c_0046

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
Our verification team has identified that the `router_fsm` module is completely non-functional.

### Observations from Log Files:


1. **FIFO2 Never Serviced**
   - **Symptom:** Sending packets with `data_in == 2’d2` never advances out of the idle/decode state.  
   - **Impact:** Traffic destined for the third FIFO simply stalls; no writes ever occur.

2. **Waiting vs. Loading State Collision**
   - **Symptom:** The machine can’t tell “wait until empty” apart from “load data” because both use the same `3’b010` encoding.  
   - **Impact:** Packets may be fed too early (overwriting non-empty FIFO) or never fed at all, depending on which path you hit.

3. **Reset Race / Latch Risk**
   - **Symptom:** On reset, uses a blocking (`=`) assignment to update `present_state` while other branches use non-blocking (`<=`).  
   - **Impact:** You get spurious intermediate states or inferred latches in synthesis, making reset behavior unreliable.

4. **Skipped Data Phase**
   - **Symptom:** The state after loading the first byte jumps straight to parity instead of the “load remaining data” state.  
   - **Impact:** All but the very first packet byte are dropped—only a single data word ever gets written before parity.

5. **“Wait” State Logic Reversed**
   - **Symptom:** The “WAIT_TILL_EMPTY” state advances when any FIFO is **not** empty, rather than waiting for emptiness.  
   - **Impact:** Instead of pausing until the target FIFO drains, the FSM spuriously moves on, likely overflowing the queue.

6. **No End-of-Packet Transition**
   - **Symptom:** In `LOAD_DATA` there’s no check for `pkt_valid == 0`, so once data loading starts, the FSM never leaves that state unless the FIFO goes full.  
   - **Impact:** Packets without any full-FIFO condition hang forever in the data-load state.

7. **Parity State Hang**
   - **Symptom:** `LOAD_PARITY` loops back to itself instead of branching to the parity-check state.  
   - **Impact:** Parity bytes get written (if at all), but the FSM locks up in that state, never recovering.

8. **Missing Parity-Check State**
   - **Symptom:** There’s no `CHECK_PARITY_ERROR` case arm at all, so entering that code value causes undefined or latch-inferred behavior.  
   - **Impact:** After parity is supposedly loaded, the FSM silently misbehaves or freezes.

9. **Mis-Asserted Outputs**
   - **Symptoms & Impacts:**
     - **`detect_add`** is asserted at every state _except_ decode, so address detect pulses at the wrong times.  
     - **`write_enb_reg`** only covers data loads, dropping writes during parity and “after full” phases.  
     - **`rst_int_reg`** ties to the wrong state, so any internal reset logic never lines up with parity-check.  
     - **`busy`** lumps too few states, so downstream logic sees the FSM as idle at inappropriate times.

### Action Required:

Please investigate and resolve the above issues.

```
/code/rtl/router/router_fsm.v                ← Buggy RTL code of router's FSM

```
