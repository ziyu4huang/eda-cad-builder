# 8-bit Decrementer

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

Subtract 1 from 8-bit input

## Module Interface

```verilog
module decrementer(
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
