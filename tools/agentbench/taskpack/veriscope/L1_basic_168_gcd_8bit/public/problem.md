# Problem 168: 8-bit GCD (Greatest Common Divisor)

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that computes the greatest common divisor (GCD) of two 8-bit unsigned input values. The circuit must produce the correct result purely combinationally (no clock). You may use a Verilog function with iterative loops to implement the Euclidean algorithm, as the loop will be unrolled at synthesis/compile time.

## Module Interface

```verilog
module gcd_8bit(
    input [7:0] a,
    input [7:0] b,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `a` (8-bit): First unsigned value (0 to 255)
- `b` (8-bit): Second unsigned value (0 to 255)

**Outputs:**
- `result` (8-bit): Greatest common divisor of `a` and `b`

**Behavior:**
- If both `a` and `b` are 0, `result` = 0
- If `a` is 0, `result` = `b`
- If `b` is 0, `result` = `a`
- Otherwise, `result` = GCD(`a`, `b`) using the Euclidean algorithm

## Examples

| a   | b   | result | Notes |
|-----|-----|--------|-------|
| 0   | 0   | 0      | Both zero |
| 0   | 5   | 5      | GCD(0,5) = 5 |
| 5   | 0   | 5      | GCD(5,0) = 5 |
| 12  | 8   | 4      | GCD(12,8) = 4 |
| 255 | 255 | 255    | GCD(255,255) = 255 |
| 6   | 4   | 2      | GCD(6,4) = 2 |
| 15  | 10  | 5      | GCD(15,10) = 5 |
| 100 | 75  | 25     | GCD(100,75) = 25 |
| 7   | 13  | 1      | Coprime numbers |
| 48  | 36  | 12     | GCD(48,36) = 12 |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- A Verilog function with a loop can be used since the loop has bounded iterations and will be unrolled at compile time
- The Euclidean algorithm repeatedly replaces the larger value with the remainder of dividing the larger by the smaller until one value becomes zero
