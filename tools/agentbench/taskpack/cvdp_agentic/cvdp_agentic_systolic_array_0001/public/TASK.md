# Task: cvdp_agentic_systolic_array_0001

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
I need to implement a **systolic array architecture** for **matrix multiplication acceleration** by integrating four **`weight_stationary_pe`** processing elements (PEs) in a **2x2 configuration**. Each PE performs **multiply-accumulate (MAC) operations** and passes intermediate results to its neighboring PE in a wavefront manner. The system should correctly **load weights, propagate input data, accumulate partial sums, and assert the `done` signal** when computations are complete.  

I have the **Processing Element module at `/code/rtl/weight_stationary_pe.sv`** and need to create the **top-level `systolic_array.sv` module**. This module must **instantiate and connect all 4 PEs**, ensure **proper data flow and synchronization**, and implement **latency-aware pipeline control**. To verify functionality, a testbench is available at **/code/verif/systolic_array_tb.sv`**. The final design should use **registered outputs for `y0` and `y1`**, maintain **low-latency operation**, and assert `done` after the computation cycles complete. 
