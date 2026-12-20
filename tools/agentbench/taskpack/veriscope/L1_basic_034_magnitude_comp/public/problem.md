# 4-bit Magnitude Comparator

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

Compare two 4-bit values (eq, gt, lt)

## Module Interface

```verilog
module magnitude_comp(
    input [3:0] a, input [3:0] b,
    output eq, output gt, output lt
);
```

## Specifications

**Inputs:**
- `a` (4-bit): Input value
- `b` (4-bit): Input value

**Outputs:**
- `eq` (1-bit): Output signal
- `gt` (1-bit): Output signal
- `lt` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
