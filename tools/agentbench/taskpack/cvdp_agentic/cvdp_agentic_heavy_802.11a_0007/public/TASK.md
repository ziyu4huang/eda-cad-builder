# Task: cvdp_agentic_heavy_802.11a_0007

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
The `Transmitter` module at `/code/Hardware/Transmitter/Transmitter.v` is designed to construct and transmit 802.11a WiFi frames. However, during testing, the module exhibited the following unexpected behaviors:

1.  **Full Transmission Test**: The module fails to generate the correct output bitstream during a full frame transmission.
2.  **Idle State Test**: The module produces an incorrect output value after reset while in the idle state.
3.  **Preamble Bits Test**: The module fails to transmit the correct PLCP preamble sequence.

### **Test Case Details**

#### **1. Full Transmission Test**
This test checks the bit-for-bit output of the transmitter against a known-good data frame. 


| Clock Cycle | `Input` | Expected `Output` | Actual `Output` |
|:-----------:|:-------:|:-----------------:|:---------------:|
| 1           | `0`     | `0`               | `1`             |
| 2           | `0`     | `1`               | `1`             |
| 3           | `1`     | `0`               | `1`             |
| 4           | `1`     | `0`               | `1`             |
| 5           | `0`     | `0`               | `1`             |
| 6           | `0`     | `0`               | `1`             |
| 7           | `0`     | `1`               | `1`             |
| 8           | `0`     | `1`               | `1`             |
| 9           | `1`     | `0`               | `1`             |
| 10          | `1`     | `1`               | `1`             |
| 11          | `0`     | `1`               | `1`             |
| 12          | `0`     | `0`               | `1`             |
| 13          | `0`     | `0`               | `1`             |

#### **2. Idle State Test**
This test checks the module's output after reset, before the `Start` signal is asserted.


| Clock Cycle | `Reset` | `Start` | Expected `Output` | Actual `Output` |
|:-----------:|:-------:|:-------:|:-----------------:|:---------------:|
| 1           | `1`     | `0`     | `0`               | `1`             |
| 2           | `0`     | `0`     | `0`               | `1`             |
| 3           | `0`     | `0`     | `0`               | `1`             |
| 4           | `0`     | `0`     | `0`               | `1`             |
| 5           | `0`     | `0`     | `0`               | `1`             |


#### **3. Preamble Bits Test**
This test checks the initial bits of the PLCP preamble. 

| Clock Cycle | `Input` | Expected `Output` | Actual `Output` |
|:-----------:|:-------:|:-----------------:|:---------------:|
| 1           | `0`     | `1`               | `1`             |
| 2           | `0`     | `1`               | `1`             |
| 3           | `1`     | `0`               | `1`             |
| 4           | `1`     | `0`               | `1`             |
| 5           | `0`     | `1`               | `1`             |
| 6           | `0`     | `1`               | `1`             |
| 7           | `0`     | `0`               | `1`             |
| 8           | `0`     | `0`               | `1`             |
| 9           | `1`     | `1`               | `1`             |
| 10          | `1`     | `1`               | `1`             |


## Task

1.  Locate the buggy RTL at `/code/Hardware/Transmitter/Transmitter.v`.
2.  Fix the logic to resolve the behavioral errors highlighted in the test cases.
3.  Place the corrected `Transmitter.v` file in `/code/Hardware/Transmitter/`.
