# NOT Gate

**Level**: 1 (Basic Combinational Logic)
**Category**: basic_gates

## Problem Description

Implement a NOT gate

## Module Interface

```verilog
module not_gate(
    input a,
    output y
);
```

## Specifications

**Inputs:**
- `a` (1-bit): Input signal

**Outputs:**
- `y` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
