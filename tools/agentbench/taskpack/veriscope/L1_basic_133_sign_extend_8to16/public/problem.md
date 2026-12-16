# Problem 133: 8-bit Sign Extend to 16-bit

**Level**: 1 (Basic Combinational Logic)
**Category**: data_conversion

## Description

Implement a sign-extension circuit that converts an 8-bit signed input to a 16-bit signed output by replicating the most significant bit (sign bit) into the upper 8 bits. This preserves the signed value when widening the data path.

## Module Interface

```verilog
module sign_extend_8to16(
    input [7:0] in_val,
    output [15:0] out_val
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `in_val` (8-bit): Input value to be sign-extended

**Outputs:**
- `out_val` (16-bit): Sign-extended output

The output is formed by replicating the sign bit (bit 7) of the input into the upper 8 bits:
- `out_val[15:8] = {8{in_val[7]}}` (8 copies of the sign bit)
- `out_val[7:0] = in_val[7:0]`

## Examples

- `in_val = 8'h00` (0): `out_val = 16'h0000` (0)
- `in_val = 8'h01` (+1): `out_val = 16'h0001` (+1)
- `in_val = 8'h7F` (+127): `out_val = 16'h007F` (+127)
- `in_val = 8'h80` (-128): `out_val = 16'hFF80` (-128)
- `in_val = 8'hFF` (-1): `out_val = 16'hFFFF` (-1)
- `in_val = 8'hFE` (-2): `out_val = 16'hFFFE` (-2)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Positive numbers (bit 7 = 0) are padded with zeros in the upper byte
- Negative numbers (bit 7 = 1) are padded with ones in the upper byte
