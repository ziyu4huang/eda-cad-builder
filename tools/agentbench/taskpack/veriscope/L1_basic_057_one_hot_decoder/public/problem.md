# One-Hot Decoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

One-hot to binary decoder (8-to-3)

## Module Interface

```verilog
module one_hot_decoder(
    input [7:0] onehot,
    output [2:0] bin, output valid
);
```

## Specifications

**Inputs:**
- `onehot` (8-bit): Input value

**Outputs:**
- `bin` (3-bit): Output value
- `valid` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
