# Problem 166: 8-bit Is Power of Two

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that determines whether an 8-bit unsigned input value is a non-zero power of two. A power of two has exactly one bit set in its binary representation.

## Module Interface

```verilog
module is_power_of_two(
    input [7:0] data,
    output result
);
```

## Specification

**Inputs:**
- `data` (8-bit): Unsigned value to test (0 to 255)

**Outputs:**
- `result` (1-bit): 1 if `data` is a non-zero power of two, 0 otherwise

**Behavior:**
- `result = 1` when `data` is one of: 1, 2, 4, 8, 16, 32, 64, 128
- `result = 0` when `data` is 0 or has more than one bit set
- The classic bit trick applies: a non-zero value is a power of two if and only if `(data & (data - 1)) == 0`

## Examples

| data | result | Notes |
|------|--------|-------|
| 0    | 0      | Zero is not a power of two |
| 1    | 1      | 2^0 |
| 2    | 1      | 2^1 |
| 3    | 0      | Two bits set (0b11) |
| 4    | 1      | 2^2 |
| 7    | 0      | Three bits set (0b111) |
| 128  | 1      | 2^7 |
| 255  | 0      | All bits set |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- This bit manipulation technique is widely used in hardware and software for efficient power-of-two checks
