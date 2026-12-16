# Problem 132: 8-bit Zero Extend to 16-bit

**Level**: 1 (Basic Combinational Logic)
**Category**: data_conversion

## Description

Implement a zero-extension circuit that converts an 8-bit input to a 16-bit output by padding the upper 8 bits with zeros. This is a common operation when working with unsigned values that need to be widened for further computation.

## Module Interface

```verilog
module zero_extend_8to16(
    input [7:0] in_val,
    output [15:0] out_val
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `in_val` (8-bit): Input value to be zero-extended

**Outputs:**
- `out_val` (16-bit): Zero-extended output

The output is formed by concatenating 8 zero bits with the input value:
- `out_val[15:8] = 8'b0`
- `out_val[7:0] = in_val[7:0]`

## Examples

- `in_val = 8'h00`: `out_val = 16'h0000`
- `in_val = 8'h01`: `out_val = 16'h0001`
- `in_val = 8'h7F`: `out_val = 16'h007F`
- `in_val = 8'h80`: `out_val = 16'h0080`
- `in_val = 8'hFF`: `out_val = 16'h00FF`

## Notes

- This is a purely combinational circuit (just wiring)
- No clock or reset signals needed
- The upper byte of the output is always zero regardless of the input
