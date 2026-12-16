# Problem 440: First-Order Sigma-Delta Modulator

**Level**: 4 (System Design)
**Category**: system

## Description

Design a first-order sigma-delta modulator that converts an 8-bit unsigned input into a 1-bit output bitstream. The density of 1s in the output bitstream is proportional to the input value.

## Module Interface

```verilog
module sigma_delta_1st(
    input clk,
    input rst,
    input [7:0] data_in,
    input valid_in,
    output reg bitstream_out
);
```

## Specification

### Architecture

The first-order sigma-delta modulator consists of:
1. **Error computation**: Compute the difference between the input and the feedback (DAC output).
2. **Integrator**: Accumulate the error over time.
3. **Quantizer**: Convert the integrator output to a 1-bit value.
4. **Feedback DAC**: Convert the 1-bit output back to the input domain for the error computation.

### Detailed Operation

The modulator maintains a signed integrator register (`accumulator`, at least 10 bits wide to avoid overflow).

On each clock cycle when `valid_in` = 1:

1. **Feedback value**: If `bitstream_out` (from the previous cycle) = 1, the feedback value is 255 (full scale). If `bitstream_out` = 0, the feedback value is 0.

2. **Error**: `error` = `data_in` - feedback value. This is a signed value.

3. **Integrator update**: `accumulator` = `accumulator` + `error`.

4. **Quantizer**: If `accumulator` >= 0, then `bitstream_out` = 1, else `bitstream_out` = 0.

When `valid_in` = 0, the modulator holds its current state (accumulator and output unchanged).

### Key Properties

- Input 0x00 (0): Output should be mostly 0s.
- Input 0xFF (255): Output should be mostly 1s.
- Input 0x80 (128): Output should alternate roughly 50/50 between 0s and 1s.

### Reset

On reset: `accumulator` = 0, `bitstream_out` = 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
