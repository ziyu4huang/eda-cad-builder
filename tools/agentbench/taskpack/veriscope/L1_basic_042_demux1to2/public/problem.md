# 1-to-2 Demultiplexer

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

1-to-2 DEMUX

## Module Interface

```verilog
module demux1to2(
    input in, input sel,
    output out0, output out1
);
```

## Specifications

**Inputs:**
- `in` (1-bit): Input signal
- `sel` (1-bit): Input signal

**Outputs:**
- `out0` (1-bit): Output signal
- `out1` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
