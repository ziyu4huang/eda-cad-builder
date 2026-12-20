# 2-to-4 Decoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

2-to-4 binary decoder

## Module Interface

```verilog
module decoder_2to4(
    input [1:0] in,
    output [3:0] out
);
```

## Specifications

**Inputs:**
- `in` (2-bit): Input value

**Outputs:**
- `out` (4-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
