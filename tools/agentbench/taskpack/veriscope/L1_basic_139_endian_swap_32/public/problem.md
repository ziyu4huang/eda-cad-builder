# Problem 139: 32-bit Endian Swap

**Level**: 1 (Basic Combinational Logic)
**Category**: data_conversion

## Description

Implement a 32-bit byte-order reversal circuit (endianness swap). The circuit rearranges the four bytes of a 32-bit input so that the most significant byte becomes the least significant byte and vice versa.

## Module Interface

```verilog
module endian_swap_32(
    input [31:0] in_val,
    output [31:0] out_val
);
```

## Specification

**Inputs:**
- `in_val` (32-bit): The input value whose byte order is to be reversed

**Outputs:**
- `out_val` (32-bit): The byte-reversed result

The byte order is reversed as follows:
- `out_val[31:24]` = `in_val[7:0]` (byte 0 moves to byte 3)
- `out_val[23:16]` = `in_val[15:8]` (byte 1 moves to byte 2)
- `out_val[15:8]` = `in_val[23:16]` (byte 2 moves to byte 1)
- `out_val[7:0]` = `in_val[31:24]` (byte 3 moves to byte 0)

Equivalently: `out_val = {in_val[7:0], in_val[15:8], in_val[23:16], in_val[31:24]}`

## Examples

- `in_val = 32'h01020304`: `out_val = 32'h04030201`
- `in_val = 32'hDEADBEEF`: `out_val = 32'hEFBEADDE`
- `in_val = 32'h00000000`: `out_val = 32'h00000000`
- `in_val = 32'hFFFFFFFF`: `out_val = 32'hFFFFFFFF`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- This operation is its own inverse: swapping twice returns the original value
- Output should be valid after propagation delay
