# Problem 215: Frequency Divider by 3 (50% Duty Cycle)

**Level**: 2 (Sequential Logic)
**Category**: clock_dividers

## Description

Design a frequency divider that divides the input clock frequency by 3 and produces an output clock with approximately 50% duty cycle. The classic technique uses a mod-3 counter with flip-flops on both the positive and negative edges of the clock, then combines them with XOR.

## Module Interface

```verilog
module freq_div3_50duty(
    input clk, input rst, output clk_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)

**Outputs:**
- `clk_out`: 1-bit divided clock output with period = 3x input clock period and ~50% duty cycle

**Behavior:**
- Maintain a 2-bit counter that counts modulo 3 (values 0, 1, 2) on the positive edge of `clk`.
- On `rst`: counter resets to 0, output goes low.
- Use the following technique for 50% duty:
  - On `posedge clk`: maintain a flip-flop `pos_out` that toggles when counter == 0.
  - On `negedge clk`: maintain a flip-flop `neg_out` that toggles when counter == 1.
  - `clk_out = pos_out | neg_out` (OR combination).
- The resulting output has a period of 3 clock cycles and approximately 50% duty cycle (high for 1.5 clock periods, low for 1.5 clock periods).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) and always @(negedge clk) blocks
- The negedge block should also reset when `rst` is high
- Follow standard synchronous design practices
