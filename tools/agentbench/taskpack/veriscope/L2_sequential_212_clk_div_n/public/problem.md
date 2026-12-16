# Problem 212: Clock Divider by N (N=6) with 50% Duty Cycle

**Level**: 2 (Sequential Logic)
**Category**: clock_dividers

## Description

Design a clock divider that divides the input clock frequency by 6, producing an output clock with a 50% duty cycle. A counter counts from 0 to 5 and the output is determined by the counter value.

## Module Interface

```verilog
module clk_div_n(
    input clk, input rst, output clk_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)

**Outputs:**
- `clk_out`: 1-bit divided clock output

**Behavior:**
- An internal 3-bit counter counts from 0 to 5, wrapping around to 0 after reaching 5.
- On `posedge clk`:
  - If `rst` is high, counter resets to 0.
  - Otherwise, counter increments by 1 (wrapping from 5 to 0).
- `clk_out` is high when counter is in the range 0-2 (first half), and low when counter is in the range 3-5 (second half).
- This produces a divide-by-6 clock with 50% duty cycle.
- The output clock period is 6 times the input clock period.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The clk_out signal is derived combinationally from the counter: clk_out = (counter < 3)
- Follow standard synchronous design practices
