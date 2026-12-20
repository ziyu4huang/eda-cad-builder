# Parity Generator

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Problem Description

Generate even parity bit for 8-bit data

## Module Interface

```verilog
module parity(
    input [7:0] in,
    output parity
);
```

## Specifications

**Inputs:**
- `in` (8-bit): Input value

**Outputs:**
- `parity` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
