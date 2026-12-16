# Problem 287: Dual-Port RAM (64x8)

**Level**: 3 (Module Design)
**Category**: memory

## Problem Description

Implement a true dual-port synchronous RAM with 64 entries of 8 bits each. Both ports can independently read and write on every clock cycle.

## Module Interface

```verilog
module dual_port_ram_64x8(
    input clk,
    input we_a,
    input we_b,
    input [5:0] addr_a,
    input [5:0] addr_b,
    input [7:0] din_a,
    input [7:0] din_b,
    output reg [7:0] dout_a,
    output reg [7:0] dout_b
);
```

## Specification

- Synchronous read and write on the positive edge of `clk` for both ports.
- When `we_a` is high, write `din_a` to `mem[addr_a]`.
- When `we_b` is high, write `din_b` to `mem[addr_b]`.
- On every clock edge, `dout_a` reads from `mem[addr_a]` and `dout_b` reads from `mem[addr_b]`.
- Read returns the value that was in memory before any write on that clock edge (read-first behavior).
- **Write collision**: If both `we_a` and `we_b` are high and `addr_a == addr_b`, port A takes priority (only `din_a` is written).

## Requirements

- Use Verilog-2005 only (no SystemVerilog).
- Synchronous design clocked on `posedge clk`.
