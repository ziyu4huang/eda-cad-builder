# Task: cvdp_agentic_axis_to_uart_0001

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
Design an `axis_to_uart_tx` module in SystemVerilog. Refer to the specification provided in `docs/axis_to_uart_tx_specs.md` and ensure you fully understand its content. The specification details the module’s parameterization for clock frequency (`CLK_FREQ`), UART bit rate (`BIT_RATE`), word size (`BIT_PER_WORD`), optional parity (0 for none, 1 for odd, 2 for even using combinational parity calculation), and configurable stop bits (`STOP_BITS_NUM`). It also describes the finite state machine (FSM) that controls the transmission process through states such as IDLE, START, DATA, PARITY, STOP1, and STOP2. The module must interface with an AXI-Stream input (using `aclk`, `aresetn`, `tdata`, `tvalid`, and `tready`) and generate a serial UART output (`TX`) with proper timing derived from a clock counter computed using the formula:

```
Cycle_per_Period = (CLK_FREQ * 1,000,000) / BIT_RATE
```

Implement the full RTL code that handles data latching from the AXI-Stream, serial output generation including start bit, data bits (transmitted LSB first), optional parity, and stop bits; correctly manage clock timing and state transitions; and ensure proper reset behavior.
