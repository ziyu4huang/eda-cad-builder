# 2-to-1 MUX (8-bit)

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

2-to-1 MUX with 8-bit inputs

## Module Interface

```verilog
module mux2to1_8bit(
    input [7:0] a, input [7:0] b, input sel,
    output [7:0] y
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value
- `sel` (1-bit): Input signal

**Outputs:**
- `y` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
