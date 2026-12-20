# Problem 120: 16-bit Count Trailing Zeros

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Implement a combinational circuit that counts the number of trailing zero bits in a 16-bit input, starting from the least significant bit (bit 0) up to the most significant bit (bit 15). The count stops at the first bit that is 1. If the input is all zeros, the count is 16.

## Module Interface

```verilog
module ctz_16(
    input [15:0] data,
    output [4:0] count
);
```

## Specification

**Inputs:**
- `data` (16-bit): Input value to count trailing zeros of

**Outputs:**
- `count` (5-bit): Number of trailing zeros (range 0 to 16)

The count represents the number of consecutive zero bits from the LSB (bit 0) until the first 1-bit is encountered. If all bits are zero, count is 16.

## Examples

- `data = 16'h0000`: `count = 16` (all zeros)
- `data = 16'h0001`: `count = 0` (LSB is 1)
- `data = 16'h0002`: `count = 1` (first 1 at bit 1)
- `data = 16'h8000`: `count = 15` (first 1 at bit 15)
- `data = 16'hFFFF`: `count = 0` (LSB is 1)
- `data = 16'hFF00`: `count = 8` (first 1 at bit 8)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
