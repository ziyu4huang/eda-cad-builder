# Priority MUX

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Problem Description

4-input priority MUX (highest bit priority)

## Module Interface

```verilog
module priority_mux(
    input [7:0] in0, input [7:0] in1, input [7:0] in2, input [7:0] in3, input [3:0] valid,
    output [7:0] y
);
```

## Specifications

**Inputs:**
- `in0` (8-bit): Input value
- `in1` (8-bit): Input value
- `in2` (8-bit): Input value
- `in3` (8-bit): Input value
- `valid` (4-bit): Input value

**Outputs:**
- `y` (8-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
