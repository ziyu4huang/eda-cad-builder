# 8-bit Add/Subtract

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

8-bit adder/subtractor with mode select

## Module Interface

```verilog
module addsub8(
    input [7:0] a, input [7:0] b, input sub,
    output [7:0] result
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value
- `sub` (1-bit): Input signal

**Outputs:**
- `result` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
