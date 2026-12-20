# 8-to-1 MUX (8-bit)

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

8-to-1 MUX with 8-bit inputs

## Module Interface

```verilog
module mux8to1_8bit(
    input [7:0] in0, input [7:0] in1, input [7:0] in2, input [7:0] in3, input [7:0] in4, input [7:0] in5, input [7:0] in6, input [7:0] in7, input [2:0] sel,
    output [7:0] y
);
```

## Specifications

**Inputs:**
- `in0` (8-bit): Input value
- `in1` (8-bit): Input value
- `in2` (8-bit): Input value
- `in3` (8-bit): Input value
- `in4` (8-bit): Input value
- `in5` (8-bit): Input value
- `in6` (8-bit): Input value
- `in7` (8-bit): Input value
- `sel` (3-bit): Input value

**Outputs:**
- `y` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
