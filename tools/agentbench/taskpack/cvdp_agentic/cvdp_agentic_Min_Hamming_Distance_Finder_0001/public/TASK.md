# Task: cvdp_agentic_Min_Hamming_Distance_Finder_0001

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
Design a `Min_Hamming_Distance_Finder` module in SystemVerilog. Refer to the specification provided in `docs/min_hamming_distance_finder_spec.md` to design the RTL. The specification describes a parameterized module that computes the minimum Hamming distance between a query vector and a set of reference vectors. The module accepts one input query and a configurable number of reference vectors and outputs the index of the reference vector with the smallest Hamming distance, along with the corresponding distance value.

## Design Considerations

- The design should be hierarchical, with the **Min_Hamming_Distance_Finder** module as the top-level and the following submodules:
  - **Bit_Difference_Counter**: Calculates the Hamming distance between two vectors.
  - **Data_Reduction**: Performs bitwise reduction (e.g., XOR) on paired bits from two vectors.
  - **Bitwise_Reduction**: Handles the actual logic operation specified (XOR in this case).
- The design should be parameterized using **BIT_WIDTH** and **REFERENCE_COUNT** to allow flexibility in vector width and number of references.
- The code should be well-documented with clear comments explaining the functionality of each major block and how the minimum distance and best match index are computed.
- The design should follow best practices in **SystemVerilog** coding, ensuring readability, modularity, and maintainability.
