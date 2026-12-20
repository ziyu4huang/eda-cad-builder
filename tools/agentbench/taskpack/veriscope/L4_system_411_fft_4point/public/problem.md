# Problem 411: 4-Point FFT (Radix-2 DIT)

**Level**: 4 (System Design)
**Category**: system

## Description

Design a sequential 4-point FFT processor using the Radix-2 Decimation-In-Time (DIT) algorithm. The FFT takes four complex input samples and produces four complex frequency-domain outputs.

## Module Interface

```verilog
module fft_4pt(
    input clk,
    input rst,
    input start,
    input signed [15:0] x0_re, x0_im,
    input signed [15:0] x1_re, x1_im,
    input signed [15:0] x2_re, x2_im,
    input signed [15:0] x3_re, x3_im,
    output reg signed [15:0] y0_re, y0_im,
    output reg signed [15:0] y1_re, y1_im,
    output reg signed [15:0] y2_re, y2_im,
    output reg signed [15:0] y3_re, y3_im,
    output reg done
);
```

## Specification

The 4-point DIT FFT uses integer arithmetic (no fixed-point scaling). The twiddle factors for a 4-point FFT are:
- W4^0 = 1 + j0
- W4^1 = 0 - j1
- W4^2 = -1 + j0
- W4^3 = 0 + j1

The algorithm proceeds in two stages:

**Stage 1** (Butterfly with stride 2, twiddle W4^0 and W4^0):
- Bit-reverse the input order: x[0], x[2], x[1], x[3]
- Butterfly 0: t0 = x[0] + x[2], t1 = x[0] - x[2]  (twiddle = W4^0 = 1)
- Butterfly 1: t2 = x[1] + x[3], t3 = x[1] - x[3]  (twiddle = W4^0 = 1)

**Stage 2** (Butterfly with stride 1, twiddles W4^0 and W4^1):
- Butterfly 0: Y[0] = t0 + W4^0 * t2 = t0 + t2
- Butterfly 1: Y[1] = t1 + W4^1 * t3 (multiply by -j)
- Butterfly 2: Y[2] = t0 - W4^0 * t2 = t0 - t2
- Butterfly 3: Y[3] = t1 - W4^1 * t3

Note: Multiplying (a+jb) by -j gives (b - ja), so:
- W4^1 * t3 = (t3_im) + j(-t3_re), i.e., real part = t3_im, imag part = -t3_re

The module is sequential:
- When `start` is asserted, inputs are captured and computation begins.
- After 2 clock cycles, `done` is asserted for one cycle and outputs are valid.
- On reset, all outputs are zero and `done` is deasserted.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- Latency: 2 clock cycles from `start` to `done`.
