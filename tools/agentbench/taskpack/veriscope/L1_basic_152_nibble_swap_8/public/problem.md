# Problem 152: 8-bit Nibble Swap

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Implement a module that swaps the upper nibble (bits [7:4]) and lower nibble (bits [3:0]) of an 8-bit input value.

## Module Interface

```verilog
module nibble_swap_8(
    input [7:0] data,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `data` (8-bit): Input data byte

**Outputs:**
- `result` (8-bit): Output with nibbles swapped

The output is formed by concatenating the lower nibble of the input with the upper nibble: `result = {data[3:0], data[7:4]}`.

## Examples

- `data = 8'hAB` (1010_1011): `result = 8'hBA` (1011_1010)
- `data = 8'hF0` (1111_0000): `result = 8'h0F` (0000_1111)
- `data = 8'h00` (0000_0000): `result = 8'h00` (0000_0000)
- `data = 8'hFF` (1111_1111): `result = 8'hFF` (1111_1111)
- `data = 8'h12` (0001_0010): `result = 8'h21` (0010_0001)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Only wiring is required; no logic gates are necessary
