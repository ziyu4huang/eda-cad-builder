# Problem 335: 8-bit Signed Sequential Divider

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design an 8-bit signed sequential divider that computes quotient and remainder using a multi-cycle restoring division algorithm. The divider handles signed operands and detects divide-by-zero.

## Module Interface

```verilog
module signed_div_8bit(
    input clk,
    input rst,
    input start,
    input signed [7:0] dividend,
    input signed [7:0] divisor,
    output reg signed [7:0] quotient,
    output reg signed [7:0] remainder,
    output reg done,
    output reg div_by_zero
);
```

## Specification

- **Start**: When `start` is pulsed high for one clock cycle, the divider captures `dividend` and `divisor` and begins the division operation. Any ongoing division is aborted.
- **Division algorithm**: Perform unsigned restoring division on the absolute values, then apply sign correction.
- **Quotient sign**: Positive if `dividend` and `divisor` have the same sign, negative otherwise.
- **Remainder sign**: The remainder has the same sign as the `dividend` (truncation toward zero, matching C/Verilog convention). For example: -7/2 = quotient -3, remainder -1.
- **Done**: `done` is asserted for exactly one clock cycle when the result is ready. The result remains stable on the outputs until a new `start` is issued.
- **Divide by zero**: If `divisor` is 0, `div_by_zero` is asserted along with `done` one cycle after `start`. `quotient` and `remainder` are set to 0.
- **Latency**: The division completes in exactly 8 clock cycles after `start` (or 1 cycle for divide-by-zero).
- On reset (`rst` high), all outputs are cleared to 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous, active-high.
