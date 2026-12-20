# Problem 160: 8-bit Saturating Subtract (Unsigned)

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that performs unsigned saturating subtraction of two 8-bit values. Instead of wrapping around on underflow, the result is clamped to zero.

## Module Interface

```verilog
module sat_sub_unsigned_8(
    input [7:0] a,
    input [7:0] b,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `a` (8-bit): Unsigned minuend (0 to 255)
- `b` (8-bit): Unsigned subtrahend (0 to 255)

**Outputs:**
- `result` (8-bit): Saturated difference

**Behavior:**
- If `a >= b`: `result = a - b` (normal subtraction)
- If `a < b`: `result = 0` (saturate to zero instead of underflowing)

## Examples

| a   | b   | result | Notes |
|-----|-----|--------|-------|
| 10  | 5   | 5      | Normal subtraction |
| 5   | 10  | 0      | Saturated (would be -5) |
| 255 | 0   | 255    | Max minus zero |
| 0   | 255 | 0      | Saturated |
| 100 | 100 | 0      | Equal values |
| 200 | 50  | 150    | Normal subtraction |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Saturating arithmetic is commonly used in image processing and DSP applications to avoid wraparound artifacts
