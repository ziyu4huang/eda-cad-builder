# Count Ones

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Problem Description

Count number of 1s in 8-bit value

## Module Interface

```verilog
module count_ones(
    input [7:0] in,
    output [3:0] count
);
```

## Specifications

**Inputs:**
- `in` (8-bit): Input value

**Outputs:**
- `count` (4-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
