# Absolute Difference

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

8-bit absolute difference |a - b|

## Module Interface

```verilog
module abs_diff(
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
