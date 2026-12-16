# 4x4 Multiplier

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

4-bit x 4-bit unsigned multiplier

## Module Interface

```verilog
module mult4x4(
    input [3:0] a, input [3:0] b,
    output [7:0] product
);
```

## Specifications

**Inputs:**
- `a` (4-bit): Input value
- `b` (4-bit): Input value

**Outputs:**
- `product` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
