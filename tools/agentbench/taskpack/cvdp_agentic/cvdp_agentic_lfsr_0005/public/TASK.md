# Task: cvdp_agentic_lfsr_0005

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
The `bit16_lfsr` module is designed to generate pseudo-random 16-bit sequences under Galois configuration, following the primitive polynomial x<sup>16</sup>+x<sup>5</sup>+x<sup>4</sup>+x<sup>3</sup>+1. However, during testing, it was observed that the module fails to generate valid pseudo-random sequences and exhibits incorrect behavior for certain bits, resulting in incomplete sequences and compromising the expected functionality of the module.

Below is a table showing the expected values and the actual values for the lfsr_8bit module:

| Clock Cycle                | Input Seed | Expected Value | Actual Value |
|----------------------------|------------|----------------|--------------|
| Clock cycle = 1, reset = 0 | FFFF       | FFFF           | FFFF         |
| Clock cycle = 2, reset = 1 | FFFF       | 5555           | D555         |
| Clock cycle = 3, reset = 1 | FFFF       | 2AAA           | EAAA         |
| Clock cycle = 4, reset = 1 | FFFF       | 1555           | F555         |
| Clock cycle = 5, reset = 1 | FFFF       | 0AAA           | FAAA         |

Identify and Fix the RTL Bug to Ensure Correct LFSR Behavior.
