# Problem 190: Modulo-N Counter (N=12)

## Description

Design a modulo-12 counter that counts from 0 to 11 and wraps back to 0. A one-cycle wrap pulse is generated when the counter transitions from 11 to 0.

## Module Interface

```verilog
module mod_n_counter (
    input clk,
    input rst,
    input enable,
    output [3:0] count,
    output wrap
);
```

## Specification

- On the positive edge of `clk`:
  - If `rst` is asserted, `count` is cleared to 0.
  - Else if `enable` is asserted:
    - If `count` equals 11 (N-1), `count` wraps to 0.
    - Otherwise, `count` increments by 1.
  - Otherwise, `count` holds its current value.
- `wrap` is a combinational output: `wrap = 1` when `count == 11` and `enable == 1`.
  This produces a one-cycle pulse coinciding with the clock edge that wraps count from 11 to 0.
- The counter counts through the sequence 0, 1, 2, ..., 10, 11, 0, 1, ...
- Use non-blocking assignments (`<=`) in clocked always blocks.
