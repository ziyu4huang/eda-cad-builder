# 2-bit Barrel MUX

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

Selects 2 consecutive bits from 4-bit input

## Module Interface

```verilog
module barrel_mux2(
    input [3:0] in, input [1:0] shift,
    output [1:0] y
);
```

## Specifications

**Inputs:**
- `in` (4-bit): Input value
- `shift` (2-bit): Input value

**Outputs:**
- `y` (2-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
