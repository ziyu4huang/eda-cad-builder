# Problem 319: 16-bit Fixed-Point Divider (8.8 Format)

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a sequential 16-bit fixed-point divider that operates in 8.8 fixed-point format (8 integer bits, 8 fractional bits). The module computes `quotient = dividend / divisor` where all values are unsigned 16-bit fixed-point numbers.

## Module Interface

```verilog
module fixed_point_div(
    input             clk,
    input             rst,
    input             start,
    input      [15:0] dividend,
    input      [15:0] divisor,
    output reg [15:0] quotient,
    output reg        done
);
```

## Specification

- All values are unsigned 16-bit in 8.8 fixed-point format.
- The division computes: `quotient_fixed = (dividend_fixed << 8) / divisor_fixed`, truncating the result to 16 bits. This effectively performs fixed-point division maintaining the 8.8 format.
- The module uses a sequential restoring division (shift-and-subtract) algorithm:
  - The numerator is `dividend << 8` (24 bits). The divisor is 16 bits.
  - It performs 24 iterations to fully divide the 24-bit numerator, producing up to 24 quotient bits.
  - In each iteration, the remainder is shifted left by 1, the next bit of the numerator (from MSB to LSB) is brought in, and the divisor is subtracted from the remainder. If the result is non-negative, the quotient bit is 1; otherwise, the quotient bit is 0 and the subtraction is undone (restoring division).
  - The final quotient is truncated/saturated to 16 bits.
- On `start` pulse (one cycle high), capture inputs and begin computation.
- After the iterations complete, assert `done` for one cycle and output the result.
- If `divisor` is zero, output `quotient = 16'hFFFF` (saturate to max).
- If the computed quotient exceeds 16 bits, output `quotient = 16'hFFFF` (saturate).
- On `rst` (synchronous, active-high), clear all state and outputs.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- `done` pulses high for one cycle when the result is ready.
