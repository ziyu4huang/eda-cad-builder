# 2-to-1 Multiplexer

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

2-to-1 MUX (1-bit inputs)

## Module Interface

```verilog
module mux2to1(
    input a, input b, input sel,
    output y
);
```

## Specifications

**Inputs:**
- `a` (1-bit): Input signal
- `b` (1-bit): Input signal
- `sel` (1-bit): Input signal

**Outputs:**
- `y` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
