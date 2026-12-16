# Problem 341: First-Order IIR Filter

**Level**: 3 (Module Design)
**Category**: dsp

## Description

Design a first-order IIR (Infinite Impulse Response) digital filter implementing the difference equation:

    y[n] = a * x[n] + b * y[n-1]

where all values are signed 8-bit, and coefficients are in Q7 fixed-point format.

## Module Interface

```verilog
module iir_1st_order(
    input            clk,
    input            rst,
    input  signed [7:0] x_in,
    input  signed [7:0] a_coeff,
    input  signed [7:0] b_coeff,
    input            data_valid,
    output reg signed [7:0] y_out,
    output reg       out_valid
);
```

## Specification

- Implements the difference equation: `y[n] = a * x[n] + b * y[n-1]`
- All data values (`x_in`, `y_out`) are signed 8-bit (range -128 to 127).
- Coefficients `a_coeff` and `b_coeff` are signed 8-bit values in Q7 format, meaning they represent fractional values in the range [-1.0, +0.9921875] (i.e., the value is `coeff / 128`).
- When `data_valid` is asserted:
  1. Compute `a * x[n]`: multiply signed 8-bit `a_coeff` by signed 8-bit `x_in` to get a signed 16-bit product, then arithmetic right-shift by 7 to convert from Q7.
  2. Compute `b * y[n-1]`: multiply signed 8-bit `b_coeff` by the previous signed 8-bit output `y_out` to get a signed 16-bit product, then arithmetic right-shift by 7.
  3. Sum the two shifted products and saturate to the signed 8-bit range [-128, 127].
  4. Register the result as the new `y_out`.
  5. Assert `out_valid` for one cycle.
- When `data_valid` is low, `y_out` holds its previous value and `out_valid` is deasserted.
- On reset (`rst` high), `y_out` is cleared to 0 and `out_valid` is deasserted. The internal previous output state (`y[n-1]`) is also cleared.

## Saturation

- After computing the sum, if the result is greater than 127, saturate to 127.
- If the result is less than -128, saturate to -128.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
- `out_valid` is asserted one cycle after `data_valid` is sampled high.
