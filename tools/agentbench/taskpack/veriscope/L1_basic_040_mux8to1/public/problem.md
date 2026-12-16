# 8-to-1 Multiplexer

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

8-to-1 MUX (1-bit inputs)

## Module Interface

```verilog
module mux8to1(
    input in0, input in1, input in2, input in3, input in4, input in5, input in6, input in7, input [2:0] sel,
    output y
);
```

## Specifications

**Inputs:**
- `in0` (1-bit): Input signal
- `in1` (1-bit): Input signal
- `in2` (1-bit): Input signal
- `in3` (1-bit): Input signal
- `in4` (1-bit): Input signal
- `in5` (1-bit): Input signal
- `in6` (1-bit): Input signal
- `in7` (1-bit): Input signal
- `sel` (3-bit): Input value

**Outputs:**
- `y` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
