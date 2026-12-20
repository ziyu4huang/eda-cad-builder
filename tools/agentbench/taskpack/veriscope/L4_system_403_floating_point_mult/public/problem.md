# Problem 403: IEEE-754 Half-Precision Floating-Point Multiplier

**Level**: 4 (System Design)
**Category**: arithmetic

## Description

Design a combinational IEEE-754 half-precision (16-bit) floating-point multiplier. The module takes two 16-bit half-precision floats and produces their product.

## Module Interface

```verilog
module fp16_mult(
    input  [15:0] a,
    input  [15:0] b,
    output [15:0] product
);
```

## Specification

### IEEE-754 Half-Precision Format (binary16)
- Bit 15: Sign (S)
- Bits 14:10: Exponent (E), 5 bits, biased by 15
- Bits 9:0: Mantissa/Fraction (F), 10 bits
- Value = (-1)^S x 2^(E-15) x 1.F (for normalized numbers)

### Multiplication Algorithm

1. **Sign**: product_sign = a_sign XOR b_sign

2. **Exponent**: product_exp = a_exp + b_exp - 15 (bias adjustment)

3. **Mantissa**: product_mantissa = {1, a_frac} * {1, b_frac}
   - Each operand has an implicit leading 1, making it 11 bits
   - 11-bit x 11-bit = 22-bit product
   - If product[21] is 1, the result needs right-shift by 1 and exponent increment

4. **Normalization**:
   - If mantissa product MSB (bit 21) is 1: take bits [20:11] as fraction, increment exponent
   - Otherwise: take bits [19:10] as fraction

### Special Cases (simplified)
- If either input is zero (exponent=0, fraction=0): output is +0 or -0 (with correct sign)
- If either exponent is 0 (denormal): treat as zero for simplicity
- If result exponent overflows (>=31): output infinity (exp=31, frac=0) with correct sign
- If result exponent underflows (<=0): output zero with correct sign
- If either input is infinity (exp=31, frac=0): output is infinity (with correct sign), unless other is zero (then output zero)
- If either input is NaN (exp=31, frac!=0): output NaN (16'h7E00)

### Reset
- This is a purely combinational module. No clock or reset.
