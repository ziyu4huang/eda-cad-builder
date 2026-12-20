# Task: cvdp_agentic_heavy_async-fifo_0003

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
The verification team has observed functional anomalies in the `async_bidir_ramif_fifo` module, which is responsible for enabling dual-clock, bidirectional communication between two independent sides (A and B), each capable of switching between read and write modes via a direction signal (`a_dir`, `b_dir`). This module also interfaces with dual-port external RAM via signals such as `o_ram_a_addr`, `o_ram_a_winc`, `o_ram_a_rinc`, and corresponding B-side equivalents.

While valid data inputs, direction control, and clock/reset signals are provided to both A and B sides, the resulting behavior of the module under test has shown inconsistencies in data propagation, pointer updates, and full/empty flag assertions. In particular, several test scenarios highlight misalignment between the written and read data — such as stale or incorrect data being read even when expected pointer synchronization and flag conditions are met. 

The `wptr_full` submodule, responsible for maintaining write pointer logic and detecting full conditions, appears to accept writes beyond capacity under certain timing conditions. Similarly, the `rptr_empty` module sometimes misreports FIFO as empty, causing valid data to be skipped. Additionally, the `sync_ptr` module, which performs cross-domain synchronization of pointers, may be failing to capture metastability or may be prematurely sampling incoming pointers. These issues are more pronounced during direction switches or near FIFO boundary conditions.

In some failing runs, the `a_rdata` or `b_rdata` output shows a value of zero, despite a valid earlier write and correct RAM preload. The `o_ram_*_addr` ports do not match between write and subsequent read cycles, indicating possible inconsistencies in binary-to-gray conversion or pointer advancement logic. These mismatches have been observed both in single-cycle tests and during multi-element streaming transactions.

These issues are reproducible across various address sizes (`ASIZE = 4`), data values, and direction sequences. Clock signals (`a_clk`, `b_clk`) are verified stable and asynchronous as expected. The testbench simulates all valid read/write transitions, including direction flips, loopback modes, and single-sided read/write operations.

**You’ll find**:  
The top-level RTL implementation in `/code/rtl/async_bidir_ramif_fifo.v`.  

Provide appropriate fix to the required module to ensure proper behavior.
