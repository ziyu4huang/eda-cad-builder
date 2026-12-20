# Task: cvdp_agentic_direct_map_cache_0001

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
Design a `direct_map_cache` module in SystemVerilog. Refer to the specification provided in `docs/direct_map_cache_spec.md` to design the RTL. The specification details a parameterizable direct-mapped cache supporting read/write operations, tag comparison for hit/miss detection, and valid/dirty bit management. Specifically, it must include:

## Requirements

1. **Parameterization**:
   - The design must be parameterizable for:
     - **Cache size**
     - **Data width**
     - **Tag width**
     - **Offset width**
   - This allows the design to scale easily to different systems.

2. **Tag Comparison Logic**:
   - Implement tag comparison logic to differentiate between cache hits and misses.

3. **Valid/Dirty Bit Management**:
   - Handle valid bit to mark cache lines as initialized or empty.
   - Track modifications using a dirty bit.

4. **Indexing and Offset Calculations**:
   - Address specific bytes within each cache line.
   - Include error detection for unaligned accesses.

5. **Synchronous Operations**:
   - Control read/write operations via the following signals:
     - `comp` (compare)
     - `write` (write)
     - `enable` (enable)

This document provides an overview of the `direct_map_cache` module design in SystemVerilog, outlining the key requirements, functionality, and design blocks.
