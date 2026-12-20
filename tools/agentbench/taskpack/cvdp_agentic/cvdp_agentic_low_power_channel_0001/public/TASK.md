# Task: cvdp_agentic_low_power_channel_0001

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
I need to implement a **low-power communication channel** that efficiently manages **data transfer, wakeup control, and Q-channel handshaking**. The **`low_power_channel.sv`** module needs to integrate a **synchronous FIFO (`sync_fifo.sv`) for buffering writes** and a **control unit (`low_power_ctrl.sv`) for managing data flow and power states**. The system should properly handle **FIFO overflow/underflow, wakeup signals, and flush operations** while ensuring minimal power consumption.  

I have the **FIFO module at `/code/rtl/sync_fifo.sv`** and the **control unit at `/code/rtl/low_power_ctrl.sv`**, and I need to create the **top-level module `/code/rtl/low_power_channel.sv`** that correctly integrates them. The module should **instantiate and connect the FIFO and control logic**, implement **Q-channel signaling (`qreqn`, `qacceptn`, `qactive`)**, and handle **read/write transactions** efficiently. To verify functionality, a testbench is available at **`/code/verif/tb_low_power_channel.sv`**. The final implementation should ensure **proper synchronization, low-latency operation, and power efficiency**
