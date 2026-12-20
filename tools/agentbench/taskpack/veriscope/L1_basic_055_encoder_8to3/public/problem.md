# 8-to-3 Encoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

8-to-3 priority encoder

## Module Interface

```verilog
module encoder_8to3(
    input [7:0] in,
    output [2:0] out, output valid
);
```

## Specifications

**Inputs:**
- `in` (8-bit): Input value

**Outputs:**
- `out` (3-bit): Output value
- `valid` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
