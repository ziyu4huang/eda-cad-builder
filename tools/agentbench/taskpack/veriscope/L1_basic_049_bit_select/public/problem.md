# Bit Selector

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

Select one bit from 8-bit input

## Module Interface

```verilog
module bit_select(
    input [7:0] in, input [2:0] sel,
    output y
);
```

## Specifications

**Inputs:**
- `in` (8-bit): Input value
- `sel` (3-bit): Input value

**Outputs:**
- `y` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
