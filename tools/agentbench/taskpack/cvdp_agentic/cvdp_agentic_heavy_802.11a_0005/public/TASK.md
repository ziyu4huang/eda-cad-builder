# Task: cvdp_agentic_heavy_802.11a_0005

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
You’ll find the `ViterbiDecoder` RTL in `/code/Hardware/Receiver/ViterbiDecoder/ViterbiDecoder.v`

The verification team has identified multiple functional Bugs in the `ViterbiDecoder.v` RTL. Specifically:

* **FSM sequencing errors**

  * In the BPMC state, the counter never advances through all symbol positions before moving on, and on reset, the FSM jumps straight back to BPMC instead of progressing through FIND_MIN → TRCBCK → OUT_STATE.
  * The FIND_MIN state updates `INDEX_MIN` but never resets `min_dist`, leading to stale comparisons.
  * Neither TRCBCK nor OUT_STATE ever advances the FSM out of their loops into the next stage.

* **Branch-metric and path-metric bugs**

  * Only one branch (state 0→0) is handled on the very first symbol; the complementary branch (state 0→32) is not correct.
  * Hamming-distance calculation omits the correct bit positions for the second output bit.

* **Traceback and output errors**

  * During traceback, `output_buffer` is never populated with the recovered bits, so OUT_STATE has nothing valid to shift out.
  * The bit-order indexing in TRCBCK is inverted, so the LSB/MSB ends up in the wrong cycle.

* **Reset and initialization oversights**

  * `Output` comes up as `1'b1` instead of the intended `1'b0`.

**Task:**  
- Analyze the ViterbiDecoder RTL and identify and fix logic bugs in:  
  - State machine transitions  
  - Path metric calculations  
  - Traceback operation  

**Deliverables:**  
Corrected RTL code with all functional fixes  
