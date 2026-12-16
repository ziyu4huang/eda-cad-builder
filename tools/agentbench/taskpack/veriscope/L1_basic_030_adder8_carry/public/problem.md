# 8-bit Adder with Carry

**Level**: 1 (Basic Combinational Logic)
**Category**: multi_bit

## Problem Description

8-bit adder with carry out

## Module Interface

```verilog
module adder8_carry(
    input [7:0] a, input [7:0] b,
    output [7:0] sum, output cout
);
```

## Specifications

**Inputs:**
- `a` (8-bit): Input value
- `b` (8-bit): Input value

**Outputs:**
- `sum` (8-bit): Output value
- `cout` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
