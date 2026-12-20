# Task: cvdp_agentic_arithmetic_progression_generator_0001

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
### **Bug Fix Request in Arithmetic progression generator RTL**  

I have the Arithmetic progression generator RTL in the current directory, and I need assistance in fixing the following bugs:  

#### **Identified Bugs:**  
1. **Overflow Handling:** Overflow occurs in `out_val` and `counter` when the input values reach their maximum limits.  
2. **Missing Condition for Sequence Length Zero:** The design lacks a check for a sequence length of `0`, leading to incorrect behavior when `0` is applied, as operations continue instead of being skipped.
  
Could you help resolve these bugs in the RTL?
