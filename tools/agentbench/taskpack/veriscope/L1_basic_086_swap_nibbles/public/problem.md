# Swap Nibbles

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Problem Description

Swap upper and lower nibbles of 8-bit value

## Module Interface

```verilog
module swap_nibbles(
    input [7:0] in,
    output [7:0] out
);
```

## Specifications

**Inputs:**
- `in` (8-bit): Input value

**Outputs:**
- `out` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
