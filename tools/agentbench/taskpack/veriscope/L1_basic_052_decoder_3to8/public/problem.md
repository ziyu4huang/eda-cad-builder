# 3-to-8 Decoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

3-to-8 binary decoder

## Module Interface

```verilog
module decoder_3to8(
    input [2:0] in,
    output [7:0] out
);
```

## Specifications

**Inputs:**
- `in` (3-bit): Input value

**Outputs:**
- `out` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
