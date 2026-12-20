# 8-bit Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

8-bit adder

## Module Interface

```verilog
module adder8(
    input [7:0] a, input [7:0] b,
    output [7:0] sum
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `sum` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
