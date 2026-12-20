# Problem 113: 8-bit Binary to Gray Code Converter

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Design a combinational circuit that converts an 8-bit binary number to its Gray code equivalent.

## Module Interface

```verilog
module bin_to_gray_8(
    input [7:0] bin_in,
    output [7:0] gray_out
);
```

## Specification

**Inputs:**
- `bin_in` (8-bit): Binary input value

**Outputs:**
- `gray_out` (8-bit): Gray code output

**Behavior:**
- The conversion formula is: `gray_out = bin_in ^ (bin_in >> 1)`
- In Gray code, consecutive values differ by exactly one bit.

## Examples

| bin_in (decimal) | bin_in (binary) | gray_out (binary) | gray_out (hex) |
|------------------|-----------------|-------------------|----------------|
| 0                | 00000000        | 00000000          | 0x00           |
| 1                | 00000001        | 00000001          | 0x01           |
| 2                | 00000010        | 00000011          | 0x03           |
| 3                | 00000011        | 00000010          | 0x02           |
| 4                | 00000100        | 00000110          | 0x06           |
| 5                | 00000101        | 00000111          | 0x07           |
| 6                | 00000110        | 00000101          | 0x05           |
| 7                | 00000111        | 00000100          | 0x04           |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
