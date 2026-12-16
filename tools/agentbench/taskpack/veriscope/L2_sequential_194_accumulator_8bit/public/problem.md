# Problem 194: 8-bit Accumulator

**Level**: 2 (Sequential Logic)
**Category**: arithmetic_sequential

## Description

Design an 8-bit accumulator that adds an 8-bit input value to a running 16-bit sum on each enabled clock cycle. The wider output register prevents overflow for many addition cycles.

## Module Interface

```verilog
module accumulator_8bit(
    input clk, input rst, input enable, input [7:0] data_in, output [15:0] accum
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `enable`: 1-bit accumulate enable (active high)
- `data_in[7:0]`: 8-bit data input value to add

**Outputs:**
- `accum[15:0]`: 16-bit accumulated sum

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `accum` resets to 16'h0000.
  - Else if `enable` is high, `accum` is updated to `accum + data_in`.
  - Otherwise, `accum` holds its current value.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The 16-bit accumulator can hold sums up to 65535 before wrapping
- Follow standard synchronous design practices
