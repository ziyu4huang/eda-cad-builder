# Task: cvdp_agentic_heavy_rvx_0002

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

The verification team has discovered that our `rvx` top-level module—which integrates a RISC-V core (`rvx_core`), memory, peripherals (UART, timer, GPIO, SPI), and a centralized interconnect (`rvx_bus`)—is exhibiting **complete functional failure** during simulation. Although the processor issues memory and I/O requests, **none of the transactions complete**:

* **No read or write transactions are acknowledged.**
* **The processor appears stuck at reset or fetching from the wrong address.**
* **UART interrupts never trigger.**
* **The GPIO and SPI peripherals show no observable activity.**
* **The timer never generates an interrupt.**

You’ll find:

* The top-level RTL in `/code/hardware/rvx.v`
* Submodules located in the same directory, including:

  * `rvx_core.v`
  * `rvx_bus.v`
  * `rvx_ram.v`
  * `rvx_uart.v`
  * `rvx_mtimer.v`
  * `rvx_gpio.v`
  * `rvx_spi.v`

 ** task**: Identify and fix the root cause(s) of the deadlock or transaction failure in the `rvx` system. Focus on broken interconnect logic, stalled bus arbitration, invalid signal routing, unacknowledged handshakes, or peripheral-side failures in address decoding, data response, or interrupt propagation.

Please provide the specific bug fix .
