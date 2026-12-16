# 4-bit Binary Counter

**Level**: 2 (Sequential Logic)
**Category**: counters

## Problem Description

4-bit up counter with synchronous reset

## Module Interface

```verilog
module counter_4bit(
    input clk, input rst, output [3:0] count
);
```

## Specifications

**Inputs:**
- `clk`: 1-bit input
- `rst`: 1-bit input

**Outputs:**
- `count`: 4-bit output

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Follow standard synchronous design practices
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
