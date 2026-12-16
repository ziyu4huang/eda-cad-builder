# Bit Mask

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Problem Description

Create mask with n lowest bits set

## Module Interface

```verilog
module bit_mask(
    input [3:0] n,
    output [7:0] mask
);
```

## Specifications

**Inputs:**
- `n` (4-bit): Input value

**Outputs:**
- `mask` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
