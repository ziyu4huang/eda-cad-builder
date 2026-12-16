# Problem 129: 8-bit Signed Saturating Add

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that adds two 8-bit signed (2's complement) numbers with saturation. Instead of wrapping around on overflow, the result should be clamped to the maximum or minimum representable value.

## Module Interface

```verilog
module signed_sat_add_8(
    input [7:0] a,
    input [7:0] b,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `a` (8-bit): First signed operand (-128 to +127)
- `b` (8-bit): Second signed operand (-128 to +127)

**Outputs:**
- `result` (8-bit): Saturated sum

**Behavior:**
- If `a + b > 127` (positive overflow), `result = 127` (0x7F)
- If `a + b < -128` (negative overflow), `result = -128` (0x80)
- Otherwise, `result = a + b`

**Overflow detection:**
- Positive overflow occurs when both operands are positive (MSB=0) but the sum is negative (MSB=1)
- Negative overflow occurs when both operands are negative (MSB=1) but the sum is positive (MSB=0)

## Examples

| a (decimal) | b (decimal) | result (decimal) | Overflow? |
|-------------|-------------|------------------|-----------|
| +100        | +50         | +127 (saturated) | Positive  |
| -100        | -50         | -128 (saturated) | Negative  |
| +50         | +30         | +80              | No        |
| -50         | -30         | -80              | No        |
| +127        | +1          | +127 (saturated) | Positive  |
| -128        | -1          | -128 (saturated) | Negative  |
| +50         | -30         | +20              | No        |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The inputs are treated as 2's complement signed values
