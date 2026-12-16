# Problem 115: 16-bit Two's Complement Negate

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that computes the two's complement negation of a 16-bit input value.

## Module Interface

```verilog
module twos_comp_16(
    input [15:0] in,
    output [15:0] out
);
```

## Specification

**Inputs:**
- `in` (16-bit): Input value

**Outputs:**
- `out` (16-bit): Two's complement negation of the input

**Behavior:**
- Compute `out = ~in + 1` (bitwise invert plus one), which is equivalent to `out = -in`.
- Note that negating `0x0000` yields `0x0000`, and negating `0x8000` yields `0x8000` (overflow case in signed arithmetic, but the bit pattern is correct for unsigned two's complement negation).

## Examples

| in (hex) | out (hex) |
|----------|-----------|
| 0x0000   | 0x0000    |
| 0x0001   | 0xFFFF    |
| 0xFFFF   | 0x0001    |
| 0x7FFF   | 0x8001    |
| 0x8000   | 0x8000    |
| 0x0100   | 0xFF00    |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
