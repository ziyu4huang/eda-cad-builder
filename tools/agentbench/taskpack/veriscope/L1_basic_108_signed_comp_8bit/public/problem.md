# Problem 108: 8-bit Signed Comparator

**Level**: 1 (Basic Combinational Logic)
**Category**: comparators

## Description

Design an 8-bit signed comparator that compares two 8-bit inputs interpreted as signed two's complement numbers. The circuit produces three mutually exclusive outputs indicating whether `a` is less than, equal to, or greater than `b`.

## Module Interface

```verilog
module signed_comp_8bit(
    input [7:0] a,
    input [7:0] b,
    output lt,
    output eq,
    output gt
);
```

## Specification

**Inputs:**
- `a` (8-bit): First operand, interpreted as signed two's complement (-128 to +127)
- `b` (8-bit): Second operand, interpreted as signed two's complement (-128 to +127)

**Outputs:**
- `lt` (1-bit): Asserted when a < b (signed comparison)
- `eq` (1-bit): Asserted when a == b
- `gt` (1-bit): Asserted when a > b (signed comparison)

Exactly one of `lt`, `eq`, `gt` is 1 at any time.

**Examples:**

| a (decimal) | b (decimal) | a (hex) | b (hex) | lt | eq | gt |
|-------------|-------------|---------|---------|----|----|-----|
| +5          | +3          | 0x05    | 0x03    | 0  | 0  | 1   |
| -1          | +1          | 0xFF    | 0x01    | 1  | 0  | 0   |
| -128        | +127        | 0x80    | 0x7F    | 1  | 0  | 0   |
| +50         | +50         | 0x32    | 0x32    | 0  | 1  | 0   |
| -10         | -20         | 0xF6    | 0xEC    | 0  | 0  | 1   |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Inputs must be interpreted as signed (two's complement), not unsigned
- Output should be valid after propagation delay
