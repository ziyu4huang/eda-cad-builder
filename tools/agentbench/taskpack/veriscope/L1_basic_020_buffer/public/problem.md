# Buffer

**Level**: 1 (Basic Combinational Logic)
**Category**: basic_gates

## Problem Description

Implement a buffer (passes input to output)

## Module Interface

```verilog
module buffer(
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
