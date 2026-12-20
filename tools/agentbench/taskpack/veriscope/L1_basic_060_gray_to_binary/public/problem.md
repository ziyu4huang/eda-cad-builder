# Gray to Binary

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Problem Description

4-bit Gray code to binary

## Module Interface

```verilog
module gray_to_binary(
    input [3:0] gray,
    output [3:0] bin
);
```

## Specifications

**Inputs:**
- `gray` (4-bit): Input value

**Outputs:**
- `bin` (4-bit): Output value

## Examples

See testbench for comprehensive test cases.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
