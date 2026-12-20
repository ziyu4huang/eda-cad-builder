# Problem 444: IEEE-754 Half-Precision Floating-Point Comparator

**Level**: 4 (System Design)
**Category**: arithmetic

## Description

Design a combinational IEEE-754 half-precision (FP16) floating-point comparator. The module compares two 16-bit FP16 numbers and outputs comparison results, correctly handling special cases including NaN, infinity, and signed zeros.

## Module Interface

```verilog
module fp16_compare(
    input [15:0] a,
    input [15:0] b,
    output gt,
    output eq,
    output lt,
    output unordered
);
```

## IEEE-754 Half-Precision Format

- Bit [15]: Sign (0 = positive, 1 = negative)
- Bits [14:10]: Exponent (5 bits, biased by 15)
- Bits [9:0]: Mantissa/fraction (10 bits)

### Special Values
- **Zero**: exponent = 0, mantissa = 0 (both +0 and -0 are equal)
- **Denormalized**: exponent = 0, mantissa != 0
- **Infinity**: exponent = 31, mantissa = 0
- **NaN**: exponent = 31, mantissa != 0

## Specification

### Comparison Rules
1. If either `a` or `b` is NaN, assert `unordered` and deassert `gt`, `eq`, `lt`.
2. +0 and -0 are considered equal.
3. +Infinity > any finite number; -Infinity < any finite number.
4. +Infinity == +Infinity; -Infinity == -Infinity.
5. For normal and denormalized numbers, compare as standard floating-point values.

### Output Encoding
- Exactly one of {`gt`, `eq`, `lt`, `unordered`} is asserted at any time.
- `gt`: a > b
- `eq`: a == b
- `lt`: a < b
- `unordered`: either operand is NaN

### Comparison Algorithm for Non-Special Cases
- If signs differ: positive > negative (unless both are zero).
- If both positive: compare {exponent, mantissa} as unsigned; larger is greater.
- If both negative: compare {exponent, mantissa} as unsigned; larger is lesser (more negative).

## Timing

- This is a purely combinational module. No clock or reset.
