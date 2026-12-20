# Problem 107: 16-bit Adder/Subtractor

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a 16-bit adder/subtractor with a mode select input and a carry/borrow output. When the mode is add, the circuit computes `a + b`. When the mode is subtract, the circuit computes `a - b` using two's complement subtraction (`a + ~b + 1`).

## Module Interface

```verilog
module addsub_16bit(
    input [15:0] a,
    input [15:0] b,
    input sub,
    output [15:0] result,
    output cout
);
```

## Specification

**Inputs:**
- `a` (16-bit): First operand
- `b` (16-bit): Second operand
- `sub` (1-bit): Mode select (0 = addition, 1 = subtraction)

**Outputs:**
- `result` (16-bit): Lower 16 bits of the operation result
- `cout` (1-bit): Carry out (addition) or borrow out (subtraction)

**Operation:**
- When `sub = 0`: `{cout, result} = a + b`
- When `sub = 1`: `{cout, result} = a + ~b + 1` (equivalent to `a - b`)

## Examples

| a      | b      | sub | cout | result |
|--------|--------|-----|------|--------|
| 0x0000 | 0x0000 | 0   | 0    | 0x0000 |
| 0x0001 | 0x0001 | 0   | 0    | 0x0002 |
| 0xFFFF | 0x0001 | 0   | 1    | 0x0000 |
| 0x0005 | 0x0003 | 1   | 1    | 0x0002 |
| 0x0000 | 0x0001 | 1   | 0    | 0xFFFF |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
