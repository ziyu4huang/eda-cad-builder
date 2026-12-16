# 4-to-2 Encoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

4-to-2 priority encoder

## Module Interface

```verilog
module encoder_4to2(
    input [3:0] in,
    output [1:0] out, output valid
);
```

## Specifications

**Inputs:**
- `in` (4-bit): Input value

**Outputs:**
- `out` (2-bit): Output value
- `valid` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
