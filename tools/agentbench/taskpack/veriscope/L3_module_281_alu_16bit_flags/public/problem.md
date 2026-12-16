# Problem 281: 16-bit ALU with Flags

**Level**: 3 (Module Design)
**Category**: alu

## Description

Design a 16-bit Arithmetic Logic Unit (ALU) that supports 9 operations and produces condition flags.

## Module Interface

```verilog
module alu_16bit_flags(
    input         clk,
    input  [15:0] a,
    input  [15:0] b,
    input  [3:0]  op,
    output [15:0] result,
    output        zero,
    output        carry,
    output        negative,
    output        overflow
);
```

## Specification

This is a **combinational** ALU. The `clk` input is provided but not used for the logic. All outputs are purely combinational based on the current inputs.

### Operations (selected by `op`):

| op   | Operation | Description                        |
|------|-----------|------------------------------------|
| 0000 | ADD       | result = a + b                     |
| 0001 | SUB       | result = a - b                     |
| 0010 | AND       | result = a & b                     |
| 0011 | OR        | result = a \| b                    |
| 0100 | XOR       | result = a ^ b                     |
| 0101 | NOT       | result = ~a                        |
| 0110 | SHL       | result = a << b[3:0]               |
| 0111 | SHR       | result = a >> b[3:0]               |
| 1000 | CMP       | result = a - b (set flags only)    |
| others| -        | result = 0, flags = 0              |

### Flags:

- **zero**: Set when result == 0
- **carry**: Carry/borrow out from ADD (op=0), SUB (op=1), or CMP (op=8). For SUB/CMP, carry represents borrow (set when a < b unsigned). Clear for all other operations.
- **negative**: Set when result[15] == 1 (sign bit)
- **overflow**: Signed overflow detection for ADD (op=0), SUB (op=1), or CMP (op=8). Clear for all other operations.

### Carry and Overflow Details:

- For ADD: `{carry, result} = a + b` (17-bit addition). Overflow when signs of a and b are the same but result sign differs.
- For SUB/CMP: `{carry, result} = a - b` (carry is the borrow bit, set when a < b in unsigned). Overflow when sign of a differs from sign of b, and result sign differs from sign of a.
