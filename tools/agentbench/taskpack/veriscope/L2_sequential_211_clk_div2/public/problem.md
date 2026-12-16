# Problem 211: Clock Divider by 2 with 50% Duty Cycle

**Level**: 2 (Sequential Logic)
**Category**: clock_dividers

## Description

Design a clock divider that divides the input clock frequency by 2, producing an output clock with a 50% duty cycle. The output toggles on every rising edge of the input clock.

## Module Interface

```verilog
module clk_div2(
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
- On `posedge clk`:
  - If `rst` is high, `clk_out` resets to 0.
  - Otherwise, `clk_out` toggles (inverts) its value.
- The output clock period is twice the input clock period.
- The output has a 50% duty cycle.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- This is the simplest possible clock divider
- Follow standard synchronous design practices
