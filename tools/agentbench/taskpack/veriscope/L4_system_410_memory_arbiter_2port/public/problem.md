# Problem 410: 2-Port Memory Arbiter with Fairness

**Level**: 4 (System Design)
**Category**: system

## Description

Design a 2-port memory arbiter that allows two requestors (A and B) to share a single memory port. The arbiter uses round-robin fairness to prevent starvation when both requestors contend simultaneously.

## Module Interface

```verilog
module mem_arbiter_2port(
    input clk,
    input rst,
    // Port A
    input req_a,
    input rw_a,           // 1=write, 0=read
    input [15:0] addr_a,
    input [7:0] wdata_a,
    output reg [7:0] rdata_a,
    output reg ready_a,
    // Port B
    input req_b,
    input rw_b,           // 1=write, 0=read
    input [15:0] addr_b,
    input [7:0] wdata_b,
    output reg [7:0] rdata_b,
    output reg ready_b,
    // Memory interface
    output reg [15:0] mem_addr,
    output reg [7:0] mem_wdata,
    input [7:0] mem_rdata,
    output reg mem_we,
    output reg mem_re
);
```

## Specification

- The arbiter operates as a simple state machine: IDLE, SERVE_A, SERVE_B.
- When only one requestor asserts its `req` signal, that requestor is served immediately on the next clock cycle.
- When both requestors assert `req` simultaneously, the arbiter uses a `last_served` register for round-robin fairness: if A was last served, B gets priority, and vice versa. On reset, A has default priority.
- In the SERVE_A or SERVE_B state, the arbiter drives `mem_addr`, `mem_wdata`, `mem_we`, and `mem_re` from the selected requestor's signals.
- For a write (`rw=1`): `mem_we` is asserted, `mem_re` is deasserted. `ready` is asserted the same cycle.
- For a read (`rw=0`): `mem_re` is asserted, `mem_we` is deasserted. `rdata` captures `mem_rdata` and `ready` is asserted the same cycle.
- The arbiter returns to IDLE after one cycle of service unless the same requestor still has `req` asserted and no contention exists.
- `ready_a` and `ready_b` are only asserted for one clock cycle per granted access.
- On reset, all outputs are cleared and the state returns to IDLE.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- Memory access completes in a single cycle (combinational memory model assumed by testbench).
