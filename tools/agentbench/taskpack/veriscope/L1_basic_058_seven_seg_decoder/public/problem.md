# 7-Segment Decoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

BCD to 7-segment decoder

## Module Interface

```verilog
module seven_seg_decoder(
    input [3:0] bcd,
    output [6:0] seg
);
```

## Specifications

**Inputs:**
- `bcd` (4-bit): Input value

**Outputs:**
- `seg` (7-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
