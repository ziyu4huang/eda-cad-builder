# Problem 346: 16-bit Multiply-Accumulate Unit

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a signed 16-bit multiply-accumulate (MAC) unit with a 40-bit accumulator. The MAC unit computes `result = result + a * b` on each valid input.

## Module Interface

```verilog
module mac_16bit(
    input            clk,
    input            rst,
    input  signed [15:0] a,
    input  signed [15:0] b,
    input            valid_in,
    input            clear_acc,
    output reg signed [39:0] result,
    output reg       valid_out
);
```

## Specification

- On each clock cycle where `valid_in` is asserted:
  1. Compute the signed 32-bit product of `a` and `b`.
  2. Sign-extend the product to 40 bits.
  3. Add the sign-extended product to the current accumulator value (`result`).
  4. Store the new value in `result`.
  5. Assert `valid_out` for one cycle.
- When `valid_in` is not asserted, `result` holds its current value and `valid_out` is deasserted.
- When `clear_acc` is asserted (synchronous), the accumulator is cleared to 0 on the next clock edge. If both `clear_acc` and `valid_in` are asserted simultaneously, the accumulator is cleared first, then the new product `a * b` is stored (i.e., `result = a * b`).
- On reset (`rst` high), `result` is cleared to 0 and `valid_out` is deasserted.
- The 40-bit accumulator provides 8 extra bits of headroom beyond the 32-bit product to allow multiple accumulations without overflow.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
- `valid_out` is asserted in the same cycle that `result` is updated.
