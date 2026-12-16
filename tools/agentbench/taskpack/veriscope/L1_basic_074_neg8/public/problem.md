# 8-bit Negation

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

Two's complement negation

## Module Interface

```verilog
module neg8(
    input [7:0] a,
    output [7:0] neg_a
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value

**Outputs:**
- `neg_a` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
