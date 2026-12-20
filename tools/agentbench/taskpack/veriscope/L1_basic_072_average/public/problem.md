# Average

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

Average of two 8-bit values (truncated)

## Module Interface

```verilog
module average(
    input [7:0] a, input [7:0] b,
    output [7:0] avg
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `avg` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
