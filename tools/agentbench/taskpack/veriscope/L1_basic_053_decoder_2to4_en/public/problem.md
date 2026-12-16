# 2-to-4 Decoder with Enable

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

2-to-4 decoder with enable

## Module Interface

```verilog
module decoder_2to4_en(
    input [1:0] in, input en,
    output [3:0] out
);
```

## Specifications

**Inputs:**
- `in` (2-bit): Input value
- `en` (1-bit): Input signal

**Outputs:**
- `out` (4-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
