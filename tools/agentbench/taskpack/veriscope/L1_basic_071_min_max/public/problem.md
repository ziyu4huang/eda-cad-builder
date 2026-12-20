# Min/Max

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

Find minimum and maximum of two 8-bit values

## Module Interface

```verilog
module min_max(
    input [7:0] a, input [7:0] b,
    output [7:0] min, output [7:0] max
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `min` (8-bit): Output value
- `max` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
