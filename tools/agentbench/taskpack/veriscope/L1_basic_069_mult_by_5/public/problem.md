# Multiply by 5

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

Multiply 8-bit input by 5

## Module Interface

```verilog
module mult_by_5(
    input [7:0] a,
    output [10:0] product
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value

**Outputs:**
- `product` (11-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
