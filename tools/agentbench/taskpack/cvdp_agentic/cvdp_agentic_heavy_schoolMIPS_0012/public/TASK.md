# Task: cvdp_agentic_heavy_schoolMIPS_0012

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
The verification team has discovered that our schoolMIPS CPU core, which fetches instructions from ROM and executes a basic instruction sequence involving immediate addition, branching, and register updates, is failing to maintain correct state during early execution cycles. While the ROM contents are correct and instruction fetch appears to function, the architectural state of the CPU does not reflect the expected outcomes.

Specifically, several general-purpose registers do not hold the correct values after executing instructions that should affect them:

- The Program Counter (PC) does not follow a monotonically increasing pattern in the first few cycles. Instead of progressing from 0 → 1 → 2, it jumps unexpectedly to 0 again, suggesting a mis-sequenced branch or PC logic issue.
- Register `r2`, which is initialized by an `addiu` instruction (`r2 ← r0 + 1`), remains zero after execution. This indicates that the ALU may not be performing the expected operation or the write-back path is corrupted.
- The ALU control logic for `add` appears to incorrectly select subtraction, based on evidence that register values are either negative or not incremented after addition instructions.
- The output clock period of the clock divider does not match the expected division factor. For `clkDevide = 0`, the output period is observed as 8 cycles instead of the expected 16, implying a shift parameter or divider width misconfiguration.
- The register read counter for `r2` does not increase during normal CPU execution, suggesting that internal register reads by the CPU are not routed correctly to update the `regReadCount` array.

You’ll find:

  - The top-level RTL in `/code/rtl/sm_top.v`
  - Supporting modules in the same directory

Identify and fix the bug in the CPU’s program control and ALU operation path. Pay special attention to how the PC is incremented or branched, how instructions are decoded into control signals, and whether the `aluControl`, `regWrite`, and `regDst` signals reflect the correct interpretation of instruction types.
