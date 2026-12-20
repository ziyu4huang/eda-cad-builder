# Task: cvdp_agentic_heavy_async-fifo_0001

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
The verification team has identified **functional inconsistencies** in the `async_fifo` module, which is responsible for providing dual-clock domain FIFO buffering with support for first-word fallthrough, programmable almost full/empty thresholds, and synchronized pointer logic.

While pointer synchronization (`sync_w2r`, `sync_r2w`) and memory access appear structurally intact and the module responds to valid write (`winc`) and read (`rinc`) pulses, the resulting control and data path behavior does not reflect expected FIFO semantics. Specifically:

*   The **`rempty` signal fails to assert** after reset or when the FIFO has been completely read, allowing reads from an empty buffer and violating flow control.
*   The **`awfull` and `arempty` flags do not assert** under correct boundary conditions when only one slot remains or one item is left unread, despite valid configuration values for `AWFULLSIZE` and `AREMPTYSIZE`.
*   The **`rdata` output is corrupted**, returning values that do not match what was written into the FIFO (`0x22` expected, `0xEE` received), even though write and read addressing appears aligned.
*   **Pointer comparison logic fails** near boundary wrap-around conditions, where `wfull` or `rempty` should toggle but remain stuck or flicker incorrectly.
*   Even with `fallthrough` enabled and internal pointers toggling, the **status flags and read output remain unsynchronized**, suggesting either broken Gray code generation or invalid CDC stage updates.

**You'll find**:
The RTL implementation of this block in `/code/rtl/async_fifo.v`.  
The supporting modules are also located in the same directory: `/code/rtl/`

Provide appropriate fix to the required module to ensure proper behavior.
