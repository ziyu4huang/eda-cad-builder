# Problem 153: 3-to-8 Decoder (Active Low)

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Implement a 3-to-8 active-low decoder. The selected output bit is driven low (0) while all other output bits remain high (1).

## Module Interface

```verilog
module decoder_3to8_low(
    input [2:0] in_val,
    output [7:0] out_val
);
```

## Specification

**Inputs:**
- `in_val` (3-bit): Binary input selecting which output line to activate (drive low)

**Outputs:**
- `out_val` (8-bit): Active-low decoded output

The output bit at position `in_val` is driven to 0, and all other output bits are driven to 1. This is the bitwise complement of a standard one-hot decoder: `out_val = ~(1 << in_val)`.

## Examples

- `in_val = 3'd0`: `out_val = 8'b11111110` (bit 0 is low)
- `in_val = 3'd1`: `out_val = 8'b11111101` (bit 1 is low)
- `in_val = 3'd4`: `out_val = 8'b11101111` (bit 4 is low)
- `in_val = 3'd7`: `out_val = 8'b01111111` (bit 7 is low)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Exactly one output bit is always low; the remaining seven are high
