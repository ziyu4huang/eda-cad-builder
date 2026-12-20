# 8-bit Less Than

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

Check if a < b (8-bit unsigned)

## Module Interface

```verilog
module less_comparator(
    input [7:0] a, input [7:0] b,
    output lt
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `lt` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
