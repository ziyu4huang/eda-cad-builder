# 4-bit Ripple Carry Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

4-bit adder with carry in/out

## Module Interface

```verilog
module adder4_carry(
    input [3:0] a, input [3:0] b, input cin,
    output [3:0] sum, output cout
);
```

## Specifications

**Inputs:**
- `a` (4-bit): Input value
- `b` (4-bit): Input value
- `cin` (1-bit): Input signal

**Outputs:**
- `sum` (4-bit): Output value
- `cout` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
