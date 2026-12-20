# Problem 169: 4-bit 2's Complement Overflow Detector

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that performs 4-bit signed (2's complement) addition or subtraction and detects signed overflow. The inputs and output are 4-bit 2's complement values representing the range -8 to +7.

## Module Interface

```verilog
module overflow_detect_4(
    input [3:0] a,
    input [3:0] b,
    input sub,
    output [3:0] result,
    output overflow
);
```

## Specification

**Inputs:**
- `a` (4-bit): First signed operand (-8 to +7 in 2's complement)
- `b` (4-bit): Second signed operand (-8 to +7 in 2's complement)
- `sub` (1-bit): Operation select: 0 = addition (a+b), 1 = subtraction (a-b)

**Outputs:**
- `result` (4-bit): The 4-bit result of the addition or subtraction (may be incorrect when overflow occurs)
- `overflow` (1-bit): 1 if signed overflow occurred, 0 otherwise

**Behavior:**
- When `sub` = 0: compute `result = a + b`, detect addition overflow
- When `sub` = 1: compute `result = a - b`, detect subtraction overflow
- Signed overflow occurs when the result cannot be represented in 4-bit 2's complement:
  - Adding two positive numbers yields a negative result
  - Adding two negative numbers yields a positive result
  - Subtracting a negative from a positive yields a negative result
  - Subtracting a positive from a negative yields a positive result

## Examples

| a (decimal) | b (decimal) | sub | result (decimal) | overflow | Notes |
|-------------|-------------|-----|------------------|----------|-------|
| 3 (0011)    | 2 (0010)    | 0   | 5 (0101)         | 0        | 3+2=5, fits |
| 5 (0101)    | 4 (0100)    | 0   | -7 (1001)        | 1        | 5+4=9, overflow |
| -3 (1101)   | -4 (1100)   | 0   | -7 (1001)        | 0        | -3+(-4)=-7, fits |
| -5 (1011)   | -4 (1100)   | 0   | 7 (0111)         | 1        | -5+(-4)=-9, overflow |
| 3 (0011)    | 5 (0101)    | 1   | -2 (1110)        | 0        | 3-5=-2, fits |
| 7 (0111)    | -1 (1111)   | 1   | -8 (1000)        | 1        | 7-(-1)=8, overflow |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The `result` output always holds the raw 4-bit computation result, even when overflow is detected
- Overflow detection is a fundamental component in ALU design
