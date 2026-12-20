# Problem 324: 16-bit Floating-Point Adder

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a combinational 16-bit floating-point adder implementing a simplified subset of IEEE 754 half-precision arithmetic.

## Module Interface

```verilog
module fp16_adder(
    input [15:0] a,
    input [15:0] b,
    output [15:0] sum
);
```

## Format

The 16-bit floating-point format:
- Bit [15]: Sign (0 = positive, 1 = negative)
- Bits [14:10]: Exponent (5 bits, biased by 15)
- Bits [9:0]: Mantissa (10 bits, implicit leading 1 for normalized numbers)

## Specification

### Normal Numbers (exponent != 0 and exponent != 31)
- Value = (-1)^sign * 2^(exponent-15) * 1.mantissa

### Special Cases
- **Zero**: exponent = 0, mantissa = 0. Both +0 (0x0000) and -0 (0x8000) are valid. Addition of +0 and -0 returns +0.
- **Denormalized numbers**: For simplicity, treat denormalized inputs (exponent = 0, mantissa != 0) as zero.
- **Infinity**: exponent = 31, mantissa = 0. +Inf = 0x7C00, -Inf = 0xFC00.
  - Inf + Inf = Inf (same sign)
  - +Inf + (-Inf) = NaN (0x7E00)
  - Inf + normal = Inf (same sign as Inf)
- **NaN**: exponent = 31, mantissa != 0. Any operation involving NaN returns NaN (0x7E00).

### Addition Algorithm
1. Extract sign, exponent, and mantissa from both inputs. Prepend implicit leading 1 to mantissa for normalized numbers (creating an 11-bit significand).
2. Align the significands by right-shifting the smaller-exponent operand's significand by the exponent difference.
3. Add or subtract the aligned significands based on the signs.
4. Normalize the result: shift the significand left or right to place the leading 1 in the correct position, adjusting the exponent accordingly.
5. Handle overflow (exponent >= 31 yields infinity) and underflow (exponent <= 0 yields zero).
6. Round toward zero (truncation) for simplicity.

### Edge Cases
- If both operands are zero, return +0.
- If one operand is zero, return the other operand.
- If the result is zero (significands cancel), return +0 (sign = 0).

## Timing

- Purely combinational (no clock input).
