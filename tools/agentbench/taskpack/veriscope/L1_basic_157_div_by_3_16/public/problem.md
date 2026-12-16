# Problem 157: 16-bit Unsigned Divider by Constant 3

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that divides a 16-bit unsigned integer by the constant 3, producing both the quotient and the remainder.

## Module Interface

```verilog
module div_by_3_16(
    input [15:0] dividend,
    output [15:0] quotient,
    output [1:0] remainder
);
```

## Specification

**Inputs:**
- `dividend` (16-bit): Unsigned integer to be divided (0 to 65535)

**Outputs:**
- `quotient` (16-bit): The integer quotient of `dividend / 3`
- `remainder` (2-bit): The remainder of `dividend % 3` (always 0, 1, or 2)

**Behavior:**
- Compute `quotient = dividend / 3` (integer division, truncated toward zero)
- Compute `remainder = dividend % 3`
- The relationship `dividend == quotient * 3 + remainder` must always hold

## Examples

| dividend | quotient | remainder |
|----------|----------|-----------|
| 0        | 0        | 0         |
| 1        | 0        | 1         |
| 2        | 0        | 2         |
| 3        | 1        | 0         |
| 100      | 33       | 1         |
| 65535    | 21845    | 0         |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The divisor is always the constant 3 (not a variable input)
- The maximum quotient is 21845 (when dividend = 65535), which fits in 16 bits
