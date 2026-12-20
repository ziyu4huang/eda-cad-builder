# Problem 283: Single-Port Synchronous RAM (32x8)

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design a single-port synchronous RAM with 32 entries of 8 bits each. Both read and write operations are synchronous (clocked).

## Module Interface

```verilog
module sync_ram_32x8(
    input        clk,
    input        we,
    input  [4:0] addr,
    input  [7:0] din,
    output [7:0] dout
);
```

## Specification

- **Write**: On the rising edge of `clk`, if `we` is asserted, `mem[addr] <= din`.
- **Read**: On the rising edge of `clk`, the data at `mem[addr]` is captured into the output register `dout`. The read occurs regardless of `we`.
- When `we` is asserted and a read occurs at the same address in the same cycle, the output `dout` captures the **old** value (read-before-write behavior). The newly written data is available on the following read cycle.
- This is a **synchronous read** (output is registered, one cycle latency).
