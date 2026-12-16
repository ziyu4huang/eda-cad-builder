# Problem 126: 4-bit Gray Code Counter Output

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Design a combinational circuit that converts a 4-bit binary counter value to its corresponding Gray code output. Gray code is a binary numeral system where two successive values differ in only one bit.

## Module Interface

```verilog
module gray_counter_comb(
    input [3:0] binary_count,
    output [3:0] gray_count
);
```

## Specification

**Inputs:**
- `binary_count` (4-bit): Binary counter value (0 to 15)

**Outputs:**
- `gray_count` (4-bit): Gray code equivalent of the binary input

**Behavior:**
- The conversion formula is: `gray_count = binary_count ^ (binary_count >> 1)`
- The MSB of the Gray code is the same as the MSB of the binary input
- Each subsequent Gray code bit is the XOR of adjacent binary bits

## Examples

| binary_count | gray_count (binary) | gray_count (hex) |
|--------------|---------------------|------------------|
| 0  (0000)    | 0000                | 0x0              |
| 1  (0001)    | 0001                | 0x1              |
| 2  (0010)    | 0011                | 0x3              |
| 3  (0011)    | 0010                | 0x2              |
| 4  (0100)    | 0110                | 0x6              |
| 5  (0101)    | 0111                | 0x7              |
| 6  (0110)    | 0101                | 0x5              |
| 7  (0111)    | 0100                | 0x4              |
| 8  (1000)    | 1100                | 0xC              |
| 9  (1001)    | 1101                | 0xD              |
| 10 (1010)    | 1111                | 0xF              |
| 11 (1011)    | 1110                | 0xE              |
| 12 (1100)    | 1010                | 0xA              |
| 13 (1101)    | 1011                | 0xB              |
| 14 (1110)    | 1001                | 0x9              |
| 15 (1111)    | 1000                | 0x8              |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The Gray code sequence ensures only one bit changes between consecutive counter values
