# 2-to-1 MUX (16-bit)

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

2-to-1 MUX with 16-bit inputs

## Module Interface

```verilog
module mux2to1_wide(
    input [15:0] a, input [15:0] b, input sel,
    output [15:0] y
);
```

## Specifications

**Inputs:**
- `a` (16-bit): Input value
- `b` (16-bit): Input value
- `sel` (1-bit): Input signal

**Outputs:**
- `y` (16-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
