# 2x2 Multiplier

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

2-bit x 2-bit unsigned multiplier

## Module Interface

```verilog
module mult2x2(
    input [1:0] a, input [1:0] b,
    output [3:0] product
);
```

## Specifications

**Inputs:**
- `a` (2-bit): Input value
- `b` (2-bit): Input value

**Outputs:**
- `product` (4-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
