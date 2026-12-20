# 8-bit Zero Detector

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

Output 1 if input is zero

## Module Interface

```verilog
module zero_detector(
    input [7:0] a,
    output is_zero
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value

**Outputs:**
- `is_zero` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
