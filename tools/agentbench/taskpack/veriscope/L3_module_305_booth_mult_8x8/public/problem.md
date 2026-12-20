# Problem 305: 8x8 Booth Multiplier (Combinational)

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a combinational 8-bit by 8-bit signed multiplier using Booth's algorithm. The inputs are signed 8-bit numbers and the output is a signed 16-bit product.

## Module Interface

```verilog
module booth_mult_8x8(
    input  signed [7:0]  a,
    input  signed [7:0]  b,
    output signed [15:0] product
);
```

## Specification

- Both `a` and `b` are signed 8-bit integers in two's complement (range: -128 to +127).
- `product` is the signed 16-bit result of `a * b`.
- The multiplier must use Booth's algorithm (radix-2):
  1. Initialize: `A` (accumulator+multiplier) is a 17-bit working register. Place `b` in the lower 8 bits, set bit -1 (booth bit) to 0, and the upper 8 bits to 0.
  2. For each of 8 iterations, examine the least significant 2 bits (current bit and previous bit):
     - `01`: Add `a` (sign-extended to 16 bits) to the upper portion
     - `10`: Subtract `a` from the upper portion
     - `00`, `11`: No operation
  3. Arithmetic right-shift the working register by 1 bit.
  4. After 8 iterations, the 16-bit result is in the working register.
- This is a purely combinational circuit (no clock or reset).
- The result must be identical to `a * b` for all signed input combinations.
