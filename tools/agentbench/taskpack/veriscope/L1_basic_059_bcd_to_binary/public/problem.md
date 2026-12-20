# BCD to Binary

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

2-digit BCD to 8-bit binary

## Module Interface

```verilog
module bcd_to_binary(
    input [7:0] bcd,
    output [7:0] bin
);
```

## Specifications

**Inputs:**
- `bcd` (8-bit): Input value

**Outputs:**
- `bin` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
