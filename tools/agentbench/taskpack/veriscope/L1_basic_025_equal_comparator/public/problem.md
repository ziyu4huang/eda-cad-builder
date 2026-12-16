# 8-bit Equality Comparator

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

Check if two 8-bit values are equal

## Module Interface

```verilog
module equal_comparator(
    input [7:0] a, input [7:0] b,
    output eq
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `eq` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
