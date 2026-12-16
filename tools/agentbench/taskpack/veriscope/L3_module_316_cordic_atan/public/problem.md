# Problem 316: CORDIC Arctangent Calculator

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a CORDIC (COordinate Rotation Digital Computer) based arctangent calculator that computes `atan2(y, x)` using the vectoring mode. The module performs 8 iterations of the CORDIC algorithm to converge on the angle.

## Module Interface

```verilog
module cordic_atan(
    input             clk,
    input             rst,
    input             start,
    input  signed [15:0] x_in,
    input  signed [15:0] y_in,
    output reg signed [15:0] angle_out,
    output reg        done
);
```

## Specification

- The module operates in **vectoring mode**: it rotates the vector (x, y) to align with the x-axis, accumulating the rotation angle.
- On `start` pulse (one cycle high), the module captures `x_in` and `y_in` and begins computation.
- The CORDIC algorithm runs for 8 iterations (iterations 0 through 7).
- At each iteration `i`:
  - If `y >= 0`: rotate clockwise (subtract atan from angle, x += y >> i, y -= x >> i)
  - If `y < 0`: rotate counter-clockwise (add atan to angle, x -= y >> i, y += x >> i)
- The pre-computed arctangent lookup table values (in fixed-point, scaled so that 90 degrees = 16384 = 0x4000) are:
  - `atan_table[0] = 8192`  (45.0 degrees)
  - `atan_table[1] = 4836`  (26.57 degrees)
  - `atan_table[2] = 2555`  (14.04 degrees)
  - `atan_table[3] = 1297`  (7.13 degrees)
  - `atan_table[4] = 651`   (3.58 degrees)
  - `atan_table[5] = 326`   (1.79 degrees)
  - `atan_table[6] = 163`   (0.90 degrees)
  - `atan_table[7] = 81`    (0.45 degrees)
- After 8 iterations, assert `done` for one cycle and output the accumulated angle in `angle_out`.
- On `rst` (synchronous, active-high), clear all state and deassert `done`.
- All arithmetic is signed 16-bit.
- The module should handle the first quadrant (x > 0, y > 0). For simplicity, inputs are assumed to be in the first quadrant or on axes.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- `done` is asserted for exactly one clock cycle when the result is ready.
