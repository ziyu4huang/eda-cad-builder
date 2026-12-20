# Problem 109: 8x8 Unsigned Multiplier

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design an 8-bit by 8-bit unsigned multiplier. The module takes two 8-bit unsigned inputs and produces their 16-bit unsigned product.

## Module Interface

```verilog
module unsigned_mult_8x8(
    input [7:0] a,
    input [7:0] b,
    output [15:0] product
);
```

## Specification

**Inputs:**
- `a` (8-bit): First unsigned operand (range 0-255)
- `b` (8-bit): Second unsigned operand (range 0-255)

**Outputs:**
- `product` (16-bit): Unsigned product of a and b (range 0-65025)

**Operation:**
- `product = a * b` (unsigned multiplication)

**Examples:**

| a   | b   | product |
|-----|-----|---------|
| 0   | 0   | 0       |
| 1   | 1   | 1       |
| 255 | 255 | 65025   |
| 0   | 255 | 0       |
| 10  | 20  | 200     |
| 128 | 2   | 256     |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The 16-bit output is wide enough to hold any product of two 8-bit values (max 255*255 = 65025)
- Output should be valid after propagation delay
