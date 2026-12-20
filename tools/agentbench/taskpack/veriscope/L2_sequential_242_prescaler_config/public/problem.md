# Problem 242: Configurable Prescaler (divide by 1,2,4,8)

**Level**: 2 (Sequential Logic)
**Category**: clock_dividers

## Description

Design a configurable clock prescaler (divider) that can divide the input clock frequency by 1, 2, 4, or 8, selected by a 2-bit control input. The output clock has a 50% duty cycle for all division ratios except divide-by-1.

## Module Interface

```verilog
module prescaler_config(
    input clk, input rst, input [1:0] div_sel,
    output clk_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `div_sel[1:0]`: 2-bit division select:
  - 2'b00: divide by 1 (clk_out = clk)
  - 2'b01: divide by 2
  - 2'b10: divide by 4
  - 2'b11: divide by 8

**Outputs:**
- `clk_out`: 1-bit divided clock output

**Behavior:**
- Use a 3-bit free-running counter that increments on each posedge clk.
- On `posedge clk`: if `rst`, counter <= 0. Else counter <= counter + 1.
- Output selection (combinational):
  - div_sel=00: clk_out = clk (pass-through)
  - div_sel=01: clk_out = counter[0] (toggles every cycle = divide by 2)
  - div_sel=10: clk_out = counter[1] (toggles every 2 cycles = divide by 4)
  - div_sel=11: clk_out = counter[2] (toggles every 4 cycles = divide by 8)
- The counter runs continuously regardless of div_sel.
- After reset, counter starts at 0, so the divided clocks start low.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The divide-by-1 mode passes through the input clock directly
- For divide-by-2 and above, the output is derived from counter bits which gives 50% duty cycle
- div_sel can be changed at any time; the output will immediately reflect the new selection
- Follow standard synchronous design practices
