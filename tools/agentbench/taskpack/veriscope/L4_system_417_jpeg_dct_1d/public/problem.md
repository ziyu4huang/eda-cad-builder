# Problem 417: 1D 8-Point DCT for JPEG

**Level**: 4 (System Design)
**Category**: system

## Description

Design a sequential 1D 8-point DCT (Discrete Cosine Transform) processor suitable for JPEG compression. This module uses a direct computation approach with scaled integer cosine coefficients.

## Module Interface

```verilog
module dct_1d_8pt(
    input clk,
    input rst,
    input start,
    input signed [7:0] x0, x1, x2, x3, x4, x5, x6, x7,
    output reg signed [15:0] y0, y1, y2, y3, y4, y5, y6, y7,
    output reg done
);
```

## Specification

### DCT Formula
The 1D DCT-II of length 8 is defined as:

Y[k] = sum_{n=0}^{7} x[n] * cos(pi*(2n+1)*k / 16)   for k=0..7

### Scaled Integer Coefficients
To avoid floating-point, we use cosine values scaled by 256 (8-bit fixed-point):

The coefficient matrix C[k][n] = round(256 * cos(pi*(2n+1)*k/16)):

```
k=0: [256, 256, 256, 256, 256, 256, 256, 256]   (DC component, all equal)
k=1: [251, 213, 142,  50, -50,-142,-213,-251]
k=2: [237, 98,  -98,-237,-237, -98,  98, 237]
k=3: [213,-50, -251,-142, 142, 251,  50,-213]
k=4: [181,-181,-181, 181, 181,-181,-181, 181]
k=5: [142,-251,  50, 213,-213, -50, 251,-142]
k=6: [ 98,-237, 237, -98, -98, 237,-237,  98]
k=7: [ 50,-142, 213,-251, 251,-213, 142, -50]
```

### Computation
Y[k] = (sum_{n=0}^{7} x[n] * C[k][n])   (no division; keep the scaled result)

The output Y[k] is a 16-bit signed value representing the scaled DCT coefficient.

### Timing
- When `start` is asserted, inputs x0..x7 are captured.
- The computation takes 3 clock cycles (pipeline stages).
- `done` is asserted for one cycle when outputs y0..y7 are valid (3 cycles after start).
- On reset, all outputs are zero and `done` is deasserted.
- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.

### Pipeline Structure
- **Stage 1**: Capture inputs and compute partial products.
- **Stage 2**: Accumulate sums for each output coefficient.
- **Stage 3**: Register final outputs.
