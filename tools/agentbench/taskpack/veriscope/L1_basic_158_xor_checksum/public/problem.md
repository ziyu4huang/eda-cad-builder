# Problem 158: 8-bit XOR Checksum

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that computes the XOR checksum of four 8-bit input bytes. XOR checksums are widely used in communication protocols and data storage for simple error detection.

## Module Interface

```verilog
module xor_checksum(
    input [7:0] byte0,
    input [7:0] byte1,
    input [7:0] byte2,
    input [7:0] byte3,
    output [7:0] checksum
);
```

## Specification

**Inputs:**
- `byte0` (8-bit): First data byte
- `byte1` (8-bit): Second data byte
- `byte2` (8-bit): Third data byte
- `byte3` (8-bit): Fourth data byte

**Outputs:**
- `checksum` (8-bit): XOR of all four input bytes

**Behavior:**
- `checksum = byte0 ^ byte1 ^ byte2 ^ byte3`
- The XOR operation is performed bitwise across all four bytes

## Examples

| byte0 | byte1 | byte2 | byte3 | checksum | Notes |
|-------|-------|-------|-------|----------|-------|
| 0x00  | 0x00  | 0x00  | 0x00  | 0x00     | All zeros |
| 0xFF  | 0xFF  | 0xFF  | 0xFF  | 0x00     | Even number of all-ones cancels |
| 0xAA  | 0x55  | 0x00  | 0x00  | 0xFF     | Complementary pair |
| 0x12  | 0x34  | 0x56  | 0x78  | 0x08     | Arbitrary values |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- XOR is associative and commutative, so the order of operations does not matter
- XOR checksum can detect any single-bit error in the original data
