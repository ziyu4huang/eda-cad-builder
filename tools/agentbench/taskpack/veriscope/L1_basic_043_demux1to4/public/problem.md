# 1-to-4 Demultiplexer

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

1-to-4 DEMUX

## Module Interface

```verilog
module demux1to4(
    input in, input [1:0] sel,
    output out0, output out1, output out2, output out3
);
```

## Specifications

**Inputs:**
- `in` (1-bit): Input signal
- `sel` (2-bit): Input value

**Outputs:**
- `out0` (1-bit): Output signal
- `out1` (1-bit): Output signal
- `out2` (1-bit): Output signal
- `out3` (1-bit): Output signal

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
