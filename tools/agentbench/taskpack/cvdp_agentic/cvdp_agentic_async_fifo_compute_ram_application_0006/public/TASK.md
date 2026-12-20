# Task: cvdp_agentic_async_fifo_compute_ram_application_0006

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
I have multiple modules with below functionalities.
#### 1. `read_to_write_pointer_sync`
Synchronizes the Gray-coded read pointer from the read clock domain to the write clock domain.

#### 2. `write_to_read_pointer_sync`
Synchronizes the Gray-coded write pointer from the write clock domain to the read clock domain.

#### 3. `wptr_full`
Handles the write pointer logic, updates the pointer upon valid writes, and detects FIFO full condition.

#### 4. `fifo_memory`
Dual-port RAM used to store the FIFO data. Supports simultaneous write and read using separate clocks.

#### 5. `rptr_empty`
Handles the read pointer logic, updates the pointer upon valid reads, and detects FIFO empty condition.

Refer to the specification provided in `docs/fifo.md` and ensure you understand its content. I want you to integrate all these modules to create a top level module named `async_fifo`.
