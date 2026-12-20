# Task: cvdp_agentic_heavy_802.11a_0001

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
The original `ViterbiDecoder` module implements a Viterbi algorithm for sequence decoding but requires modifications to its core functional blocks. Based on the module's architecture and state machine design, implement the following functions while maintaining the existing functionality:

1. **Enhance Branch and Path Metric Calculation (BPMC)**
   - Implement a more efficient branch metric calculation that reduces combinatorial logic
   - Include parallel processing for multiple state paths

2. **Add Traceback Optimization**
   - Implement a register-based traceback buffer to store survivor paths
   - Add early termination when the optimal path converges

3. **Add New Internal Control Signals**

**Implementation Requirements:**
- Maintain the existing 4-state FSM (BPMC, FIND_MIN, TRCBCK, OUT_STATE)
- All outputs must be registered
- Add parameter for adjustable traceback length (default 16)
- Include clock gating for low-power operation during the FIND_MIN state.

---

### **ViterbiDecoder Functional Specification**

#### Module Interface

**IO Port List**

* **Input** (input, 1 bit) – hard-decision received bit
* **Reset** (input, 1 bit) – asynchronous active-HIGH reset
* **Clock** (input, 1 bit) – positive-edge system clock
* **Output** (output, 1 bit) – hard-decision decoded bit

**Parameter**:

* `MAX_LENGTH = 16` (traceback depth, number of decoded symbols produced per block)


#### Overview

This module implements a 64-state Viterbi decoder with a fixed traceback depth of `MAX_LENGTH`.  It processes a continuous stream of received bits and, for each block of `MAX_LENGTH` symbols, produces `MAX_LENGTH` decoded bits.


#### Functional Operation

When **Reset** is de-asserted (`Reset = 0`), on each rising edge of **Clock**, the decoder cycles through four phases:

1. **Branch Metric & Path Update**

   * For each new received bit pair (two successive hard-decision bits):

     * Compute the Hamming distance between the received pair and each possible encoder output for every trellis state.
     * Add that distance to the accumulated metric of each predecessor state.
     * Select, for each next state, the predecessor with the lower total metric, and record both the updated metric and that survivor choice.

2. **Minimum-Metric Selection**

   * After exactly `MAX_LENGTH` bit pairs have been processed, scan all 64 accumulated metrics, find the smallest one, and note its corresponding state index.

3. **Traceback**

   * From the minimum-metric state, walk backward through the recorded survivor choices for `MAX_LENGTH` steps.
   * Each step yields one decoded information bit (the most significant bit of the chosen predecessor’s label).
   * Collect these `MAX_LENGTH` bits into an output buffer in reverse order (so that the oldest decoded bit is at the front).

4. **Serial Output**

   * Over the next `MAX_LENGTH` clock cycles, shift the contents of the output buffer out one bit per cycle onto **Output**.
   * Once all bits have been emitted, automatically return to phase (1) and begin decoding the next block of `MAX_LENGTH` input symbols.


#### Timing & Throughput

* **Throughput**: One decoded bit per clock, after an initial latency of approximately `2·MAX_LENGTH` cycles (accumulation + traceback + output).
* **Latency**:

  * Metric accumulation: `MAX_LENGTH` cycles
  * Traceback: `MAX_LENGTH` cycles
  * Total before first decoded bit appears: \~`2·MAX_LENGTH` clocks


#### Constraints & Assumptions

* All arithmetic is unsigned.
* No soft-decision input: purely hard-decision Viterbi decoding.
* No external memory or arbitration: all data structures are on-chip.
* Decoder automatically pipelines through blocks with no additional handshaking.
