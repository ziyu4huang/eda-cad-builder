# Problem 431: CORDIC Sine/Cosine Generator

**Level**: 4 (System Design)
**Category**: system

## Description

Design a CORDIC (COordinate Rotation Digital Computer) engine that computes sine and cosine of an input angle using 12 iterative rotations. The design uses 16-bit signed fixed-point arithmetic.

## Module Interface

```verilog
module cordic_sincos(
    input clk,
    input rst,
    input start,
    input [15:0] angle,
    output reg signed [15:0] sin_out,
    output reg signed [15:0] cos_out,
    output reg done
);
```

## Specification

### Angle Representation
- The input `angle` is an unsigned 16-bit value representing an angle in the range [0, 360) degrees mapped linearly:
  - 0 corresponds to 0 degrees
  - 16384 (0x4000) corresponds to 90 degrees
  - 32768 (0x8000) corresponds to 180 degrees
  - 49152 (0xC000) corresponds to 270 degrees
  - 65536 (wraps to 0) corresponds to 360 degrees

### Quadrant Mapping
- Before running CORDIC iterations, map the angle to the first quadrant (0 to 90 degrees):
  - **Quadrant 1** (0 to 16383): Use angle directly. No sign adjustment.
  - **Quadrant 2** (16384 to 32767): Use `32768 - angle`. Negate cos at the end.
  - **Quadrant 3** (32768 to 49151): Use `angle - 32768`. Negate both sin and cos at the end.
  - **Quadrant 4** (49152 to 65535): Use `65536 - angle`. Negate sin at the end.

### CORDIC Algorithm (Rotation Mode)
- Initialize:
  - `x = 16'sd19898` (0.60725 * 32768, the CORDIC gain compensation factor K)
  - `y = 16'sd0`
  - `z = mapped_angle` (first-quadrant angle as signed 16-bit)
- For each iteration `i` from 0 to 11:
  - If `z >= 0`: rotate counter-clockwise
    - `x_new = x - (y >>> i)`
    - `y_new = y + (x >>> i)`
    - `z_new = z - atan_table[i]`
  - Else: rotate clockwise
    - `x_new = x + (y >>> i)`
    - `y_new = y - (x >>> i)`
    - `z_new = z + atan_table[i]`
  - where `>>>` is arithmetic right shift
- After 12 iterations: `x` approximates `cos(angle) * 32768`, `y` approximates `sin(angle) * 32768`.

### Arctangent Lookup Table
The table stores `atan(2^-i)` scaled to the angle representation (multiply by 65536/360):

| i  | atan value |
|----|-----------|
| 0  | 8192      |
| 1  | 4836      |
| 2  | 2555      |
| 3  | 1297      |
| 4  | 651       |
| 5  | 326       |
| 6  | 163       |
| 7  | 81        |
| 8  | 41        |
| 9  | 20        |
| 10 | 10        |
| 11 | 5         |

### Operation
1. When `start` is pulsed high, capture the input angle, perform quadrant mapping, and begin iterating.
2. Perform one CORDIC iteration per clock cycle (12 cycles total).
3. After 12 iterations, apply the quadrant sign corrections and output the results.
4. Assert `done` for one clock cycle when results are ready.
5. The module is idle until the next `start` pulse.

### Output Format
- `sin_out` and `cos_out` are signed 16-bit values where 32767 represents approximately +1.0 and -32768 represents approximately -1.0.

### Reset
- On synchronous active-high reset, outputs are cleared and the module returns to idle.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
