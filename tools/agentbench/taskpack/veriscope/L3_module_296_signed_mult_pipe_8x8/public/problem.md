# Problem 296: Signed 8x8 Multiplier with Pipeline

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a 2-stage pipelined signed 8-bit multiplier. The pipeline introduces a 2-clock-cycle latency from input to output.

## Module Interface

```verilog
module signed_mult_pipe_8x8(
    input clk,
    input rst,
    input signed [7:0] a,
    input signed [7:0] b,
    input valid_in,
    output reg signed [15:0] product,
    output reg valid_out
);
```

## Specification

- **Stage 1** (clock cycle 1): Register the inputs `a` and `b`, and propagate `valid_in` to an internal valid signal.
- **Stage 2** (clock cycle 2): Compute the signed product of the registered inputs and register the result into `product`. Propagate the internal valid signal to `valid_out`.
- The total latency from input to output is exactly 2 clock cycles.
- On reset (`rst` high), all pipeline registers are cleared and `valid_out` is deasserted.
- `valid_out` pulses high for one cycle corresponding to each `valid_in` pulse, delayed by 2 cycles.
- Inputs `a` and `b` are treated as signed (two's complement) 8-bit values.
- The product is a signed 16-bit result.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
