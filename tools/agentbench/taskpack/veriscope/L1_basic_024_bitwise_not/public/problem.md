# 8-bit Bitwise NOT

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

8-bit bitwise NOT operation

## Module Interface

```verilog
module bitwise_not(
    input [7:0] a,
    output [7:0] y
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value

**Outputs:**
- `y` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
