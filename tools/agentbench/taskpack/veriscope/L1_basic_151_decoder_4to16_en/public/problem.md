# Problem 151: 4-to-16 Decoder with Enable

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Implement a 4-to-16 decoder with an active-high enable input. When enabled, the decoder sets exactly one of the 16 output bits high based on the 4-bit input value. When disabled, all outputs are zero.

## Module Interface

```verilog
module decoder_4to16_en(
    input [3:0] in_val,
    input enable,
    output [15:0] out_val
);
```

## Specification

**Inputs:**
- `in_val` (4-bit): Binary input selecting which output line to activate
- `enable` (1-bit): Active-high enable signal

**Outputs:**
- `out_val` (16-bit): One-hot decoded output

When `enable` is high, the output bit at position `in_val` is set to 1 and all other output bits are 0. When `enable` is low, all output bits are 0 regardless of the input value.

## Examples

- `enable=1, in_val=0`: `out_val = 16'h0001`
- `enable=1, in_val=5`: `out_val = 16'h0020`
- `enable=1, in_val=15`: `out_val = 16'h8000`
- `enable=0, in_val=5`: `out_val = 16'h0000`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The output is always one-hot (when enabled) or zero (when disabled)
