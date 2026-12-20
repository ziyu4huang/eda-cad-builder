# Sign Extend

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

Sign-extend 4-bit to 8-bit

## Module Interface

```verilog
module sign_extend(
    input [3:0] in,
    output [7:0] out
);
```

## Specifications

**Inputs:**
- `in` (4-bit): Input value

**Outputs:**
- `out` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
