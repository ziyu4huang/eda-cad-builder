# Problem 318: 2x2 Matrix Multiplier

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a sequential 2x2 signed matrix multiplier. The module computes C = A * B where A, B, and C are 2x2 matrices. Matrix elements are signed 8-bit inputs and signed 16-bit outputs.

## Module Interface

```verilog
module matrix_mult_2x2(
    input             clk,
    input             rst,
    input             start,
    input  signed [7:0] a00, a01, a10, a11,
    input  signed [7:0] b00, b01, b10, b11,
    output reg signed [15:0] c00, c01, c10, c11,
    output reg        done
);
```

## Specification

- **Matrix multiplication**: C = A * B where:
  - `c00 = a00*b00 + a01*b10`
  - `c01 = a00*b01 + a01*b11`
  - `c10 = a10*b00 + a11*b10`
  - `c11 = a10*b01 + a11*b11`
- On `start` pulse (one cycle high), capture all inputs and begin computation.
- The computation is performed **sequentially** using a shared multiplier:
  - Cycle 1: Compute first partial products for each output element (e.g., a00*b00, a00*b01, a10*b00, a10*b01)
  - Cycle 2: Compute second partial products and accumulate (e.g., add a01*b10, a01*b11, a11*b10, a11*b11)
  - Cycle 3: Output results, assert `done` for one cycle
- On `rst` (synchronous, active-high), clear all outputs and internal state, deassert `done`.
- `done` is asserted for exactly one clock cycle when the result is ready.
- All inputs are signed 8-bit two's complement.
- All outputs are signed 16-bit to hold the full multiply-accumulate result.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- Total latency from `start` to `done` is 3 clock cycles.
