# One-Hot Encoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

Binary to one-hot encoder (3-to-8)

## Module Interface

```verilog
module one_hot_encoder(
    input [2:0] bin,
    output [7:0] onehot
);
```

## Specifications

**Inputs:**
- `bin` (3-bit): Input value

**Outputs:**
- `onehot` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
