# Problem 130: 8-bit Absolute Value (Signed)

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that computes the absolute value of an 8-bit signed (2's complement) number. The circuit must also detect the special overflow case when the input is -128, which cannot be represented as a positive 8-bit signed value.

## Module Interface

```verilog
module signed_abs_8(
    input [7:0] in_val,
    output [7:0] out_val,
    output overflow
);
```

## Specification

**Inputs:**
- `in_val` (8-bit): Signed input value in 2's complement (-128 to +127)

**Outputs:**
- `out_val` (8-bit): Absolute value of the input
- `overflow` (1-bit): High if the input is -128 (0x80), which cannot be negated in 8-bit signed

**Behavior:**
- If `in_val >= 0` (MSB is 0): `out_val = in_val`, `overflow = 0`
- If `in_val < 0` and `in_val != -128`: `out_val = -in_val`, `overflow = 0`
- If `in_val == -128` (0x80): `out_val = 0x7F` (127, the closest representable value), `overflow = 1`

## Examples

| in_val (decimal) | in_val (hex) | out_val (hex) | overflow |
|-------------------|-------------|---------------|----------|
| 0                 | 0x00        | 0x00          | 0        |
| 1                 | 0x01        | 0x01          | 0        |
| 127               | 0x7F        | 0x7F          | 0        |
| -1                | 0xFF        | 0x01          | 0        |
| -127              | 0x81        | 0x7F          | 0        |
| -128              | 0x80        | 0x7F          | 1        |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The special case of -128 is important because negating it in 2's complement yields -128 again (overflow)
