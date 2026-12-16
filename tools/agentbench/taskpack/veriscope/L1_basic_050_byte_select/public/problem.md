# Byte Selector

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

Select one byte from 32-bit input

## Module Interface

```verilog
module byte_select(
    input [31:0] in, input [1:0] sel,
    output [7:0] y
);
```

## Specifications

**Inputs:**
- `in` (32-bit): Input value
- `sel` (2-bit): Input value

**Outputs:**
- `y` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
