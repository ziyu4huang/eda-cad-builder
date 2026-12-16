# 4-to-1 Multiplexer

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

4-to-1 MUX (1-bit inputs)

## Module Interface

```verilog
module mux4to1(
    input a, input b, input c, input d, input [1:0] sel,
    output y
);
```

## Specifications

**Inputs:**
- `a` (1-bit): Input signal
- `b` (1-bit): Input signal
- `c` (1-bit): Input signal
- `d` (1-bit): Input signal
- `sel` (2-bit): Input value

**Outputs:**
- `y` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
