# Problem 114: 8-bit Thermometer to Binary Decoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Design a combinational circuit that converts an 8-bit thermometer-coded input to a 4-bit binary count of set bits.

## Module Interface

```verilog
module thermo_to_bin(
    input [7:0] thermo,
    output [3:0] bin_out
);
```

## Specification

**Inputs:**
- `thermo` (8-bit): Thermometer-coded input. Valid thermometer codes consist of contiguous 1s starting from the LSB (bit 0). The 9 valid codes are: `00000000`, `00000001`, `00000011`, `00000111`, `00001111`, `00011111`, `00111111`, `01111111`, `11111111`.

**Outputs:**
- `bin_out` (4-bit): Binary count of set bits (0 through 8)

**Behavior:**
- For valid thermometer codes, `bin_out` equals the number of contiguous 1s starting from bit 0.
- Only the 9 valid thermometer codes will be applied as inputs during testing.

## Examples

| thermo (binary) | bin_out (decimal) |
|-----------------|-------------------|
| 00000000        | 0                 |
| 00000001        | 1                 |
| 00000011        | 2                 |
| 00000111        | 3                 |
| 00001111        | 4                 |
| 00011111        | 5                 |
| 00111111        | 6                 |
| 01111111        | 7                 |
| 11111111        | 8                 |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
- Only valid thermometer codes need to be handled correctly
