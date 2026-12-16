# Right Shift

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Problem Description

8-bit logical right shift by 1

## Module Interface

```verilog
module right_shift(
    input [7:0] in,
    output [7:0] out
);
```

## Specifications

**Inputs:**
- `in` (8-bit): Input value

**Outputs:**
- `out` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
