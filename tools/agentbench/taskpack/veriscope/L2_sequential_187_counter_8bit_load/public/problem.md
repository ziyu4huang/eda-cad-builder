# Problem 187: 8-bit Up Counter with Synchronous Load

## Description

Design an 8-bit up counter with synchronous reset, parallel load capability, and count enable. The counter supports loading an arbitrary value and counting up from that value when enabled.

## Module Interface

```verilog
module counter_8bit_load (
    input clk,
    input rst,
    input load,
    input [7:0] data_in,
    input enable,
    output [7:0] count
);
```

## Specification

- On the positive edge of `clk`:
  - If `rst` is asserted, `count` is cleared to 0.
  - Else if `load` is asserted, `count` is loaded with `data_in`.
  - Else if `enable` is asserted, `count` increments by 1.
  - Otherwise, `count` holds its current value.
- The counter wraps naturally from 255 to 0.
- Priority: `rst` > `load` > `enable`.
- Use non-blocking assignments (`<=`) in clocked always blocks.
