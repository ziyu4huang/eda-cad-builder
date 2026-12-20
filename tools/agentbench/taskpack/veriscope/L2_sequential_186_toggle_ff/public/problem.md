# Problem 186: Toggle Flip-Flop

## Description

Design a toggle (T) flip-flop with synchronous reset. When the toggle input is asserted, the output inverts on each clock edge. When the toggle input is deasserted, the output holds.

## Module Interface

```verilog
module toggle_ff (
    input clk,
    input rst,
    input t,
    output q
);
```

## Specification

- On the positive edge of `clk`:
  - If `rst` is asserted, `q` is cleared to 0.
  - Else if `t` is 1, `q` toggles (inverts its current value).
  - Else (`t` is 0), `q` holds its current value.
- Use non-blocking assignments (`<=`) in clocked always blocks.
