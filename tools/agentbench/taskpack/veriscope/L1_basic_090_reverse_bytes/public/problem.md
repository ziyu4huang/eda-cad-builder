# Reverse Bytes

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Problem Description

Reverse byte order of 16-bit value

## Module Interface

```verilog
module reverse_bytes(
    input [15:0] in,
    output [15:0] out
);
```

## Specifications

**Inputs:**
- `in` (16-bit): Input value

**Outputs:**
- `out` (16-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
