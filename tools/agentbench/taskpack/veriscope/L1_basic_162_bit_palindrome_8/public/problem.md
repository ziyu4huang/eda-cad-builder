# Problem 162: 8-bit Bit Palindrome Check

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that checks whether an 8-bit input has a palindromic bit pattern. A bit pattern is a palindrome if it reads the same forwards and backwards, meaning bit[0] == bit[7], bit[1] == bit[6], bit[2] == bit[5], and bit[3] == bit[4].

## Module Interface

```verilog
module bit_palindrome_8(
    input [7:0] data,
    output is_palindrome
);
```

## Specification

**Inputs:**
- `data` (8-bit): The input value to check

**Outputs:**
- `is_palindrome` (1-bit): 1 if the bit pattern is a palindrome, 0 otherwise

**Behavior:**
- Check if `data[0] == data[7]`, `data[1] == data[6]`, `data[2] == data[5]`, and `data[3] == data[4]`
- If all four conditions hold, output 1; otherwise output 0

## Examples

| data (hex) | data (binary) | is_palindrome | Notes                    |
|------------|---------------|---------------|--------------------------|
| 0x00       | 00000000      | 1             | All zeros, palindrome    |
| 0xFF       | 11111111      | 1             | All ones, palindrome     |
| 0x81       | 10000001      | 1             | Symmetric pattern        |
| 0x18       | 00011000      | 1             | Symmetric pattern        |
| 0x01       | 00000001      | 0             | Not symmetric            |
| 0xF0       | 11110000      | 0             | Not symmetric            |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Palindrome detection is useful in error detection and pattern matching
