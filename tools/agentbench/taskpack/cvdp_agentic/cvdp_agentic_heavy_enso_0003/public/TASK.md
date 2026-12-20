# Task: cvdp_agentic_heavy_enso_0003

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
Modify the `flow_director` module so it has an option to use round-robin for fallback queues. To do that, use both the `tb_flow_director.sv` file and the description below as a reference for the updated interface and its expected behavior by analyzing its logic and comments. For now, only update the `flow_director` module without changing the connections to other modules.

The updated `flow_director` module adds a 1-bit input, `enable_rr`, used to control whether fallback queues are selected via round-robin or hash-based logic. Internally, there should be a `next_rr_queue` register, which resets to zero when `rst` is asserted and increments each cycle when `enable_rr` is high, with the result masked by `fallback_q_mask`. Packets that do not match any entry in the flow table are sent to a fallback queue using a hash of the 5-tuple or round robin (if enabled). If no fallback queue is configured, the packet should be dropped.
