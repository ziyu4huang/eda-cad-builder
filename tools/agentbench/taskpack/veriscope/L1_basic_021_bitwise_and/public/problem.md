# 8-bit Bitwise AND

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

8-bit bitwise AND operation

## Module Interface

```verilog
module bitwise_and(
    input [7:0] a, input [7:0] b,
    output [7:0] y
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `y` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
