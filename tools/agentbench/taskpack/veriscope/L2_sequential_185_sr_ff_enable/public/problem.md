# Problem 185: SR Flip-Flop with Enable

## Description

Design an SR (Set-Reset) flip-flop with a synchronous reset and an enable input. When the enable signal is inactive, the flip-flop holds its current state regardless of S and R inputs.

## Module Interface

```verilog
module sr_ff_enable (
    input clk,
    input rst,
    input en,
    input s,
    input r,
    output q
);
```

## Specification

- On the positive edge of `clk`:
  - If `rst` is asserted, `q` is cleared to 0.
  - Else if `en` is asserted:
    - If `s=1` and `r=0`, `q` is set to 1.
    - If `s=0` and `r=1`, `q` is cleared to 0.
    - If `s=1` and `r=1`, `q` holds its current value (no change).
    - If `s=0` and `r=0`, `q` holds its current value (no change).
  - Else (enable inactive), `q` holds its current value.
- Use non-blocking assignments (`<=`) in clocked always blocks.
