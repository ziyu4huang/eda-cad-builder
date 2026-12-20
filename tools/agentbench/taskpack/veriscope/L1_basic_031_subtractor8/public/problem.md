# 8-bit Subtractor

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

8-bit subtractor

## Module Interface

```verilog
module subtractor8(
    input [7:0] a, input [7:0] b,
    output [7:0] diff
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `diff` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
