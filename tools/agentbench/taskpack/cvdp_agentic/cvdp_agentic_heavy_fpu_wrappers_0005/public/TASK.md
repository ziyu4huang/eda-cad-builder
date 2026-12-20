# Task: cvdp_agentic_heavy_fpu_wrappers_0005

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
 
The verification team has observed incorrect behavior in the `pre_norm` module, which is responsible for aligning floating-point operands and preparing them for addition/subtraction operations. While valid IEEE 754 operands are provided through input ports, the outputs exhibit incorrect fraction alignment and sign determination. 
Specifically:  
. Denormalized operands lose precision during alignment shifts  
. Subtraction operations produce inverted sign results  
. Large exponent differences cause fraction corruption  
These issues occur despite valid input formats and proper control signal sequencing, manifesting across all rounding modes and operand combinations. The failures compromise arithmetic accuracy in downstream units, particularly for underflow/overflow handling and special number processing.  
You’ll find the top-level RTL implementation in `fpu-wrappers/resources/opencores/pre_norm.v`
Identify and correct the fraction assignment logic in the pre-normalization unit to ensure proper hidden bit recovery and sign 
determination.
