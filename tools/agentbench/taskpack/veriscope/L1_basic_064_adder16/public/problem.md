# 16-bit Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

16-bit adder

## Module Interface

```verilog
module adder16(
    input [15:0] a, input [15:0] b,
    output [15:0] sum
);
```

## Specifications

**Inputs:**
- `a` (16-bit): Input value
- `b` (16-bit): Input value

**Outputs:**
- `sum` (16-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
