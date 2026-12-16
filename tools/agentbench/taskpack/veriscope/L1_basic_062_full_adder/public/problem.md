# Full Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Problem Description

1-bit full adder

## Module Interface

```verilog
module full_adder(
    input a, input b, input cin,
    output sum, output cout
);
```

## Specifications

**Inputs:**
- `a` (1-bit): Input signal
- `b` (1-bit): Input signal
- `cin` (1-bit): Input signal

**Outputs:**
- `sum` (1-bit): Output signal
- `cout` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
