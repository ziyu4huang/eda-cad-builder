# Problem 111: 8-bit Find First Set Bit

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that finds the position of the least-significant set bit (first '1' from the right) in an 8-bit input value.

## Module Interface

```verilog
module find_first_one_8(
    input [7:0] data,
    output [2:0] position,
    output valid
);
```

## Specification

**Inputs:**
- `data` (8-bit): Input value to search

**Outputs:**
- `position` (3-bit): Position (0-7) of the least-significant set bit
- `valid` (1-bit): High if any bit in `data` is set, low if `data` is all zeros

**Behavior:**
- Scan `data` from bit 0 (LSB) to bit 7 (MSB) and report the position of the first '1' found.
- If `data == 8'b0`, then `valid = 0` and `position` is don't-care (may be any value; testbench checks `valid` only in this case).
- If `data != 8'b0`, then `valid = 1` and `position` indicates the index of the lowest set bit.

## Examples

| data (binary) | position | valid |
|---------------|----------|-------|
| 00000000      | x        | 0     |
| 00000001      | 0        | 1     |
| 00000010      | 1        | 1     |
| 00000100      | 2        | 1     |
| 10000000      | 7        | 1     |
| 11111111      | 0        | 1     |
| 00110000      | 4        | 1     |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
