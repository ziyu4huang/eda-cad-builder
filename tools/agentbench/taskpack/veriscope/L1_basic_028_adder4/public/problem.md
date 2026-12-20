# 4-bit Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

4-bit adder (no carry out)

## Module Interface

```verilog
module adder4(
    input [3:0] a, input [3:0] b,
    output [3:0] sum
);
```

## Specifications

**Inputs:**
- `a` (4-bit): Input value
- `b` (4-bit): Input value

**Outputs:**
- `sum` (4-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
