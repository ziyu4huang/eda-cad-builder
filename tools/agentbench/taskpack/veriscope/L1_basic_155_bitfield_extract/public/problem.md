# Problem 155: 8-bit Bitfield Extract

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Implement a module that extracts a variable-width bitfield from an 8-bit data value. The extraction starts at a specified bit position and spans a given number of bits. The extracted bits are right-aligned in the output with upper bits zeroed.

## Module Interface

```verilog
module bitfield_extract(
    input [7:0] data,
    input [2:0] start,
    input [2:0] width_m1,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `data` (8-bit): Source data from which to extract the bitfield
- `start` (3-bit): Starting bit position (0 to 7) of the field to extract
- `width_m1` (3-bit): Width minus one of the field (0 means extract 1 bit, 7 means extract 8 bits)

**Outputs:**
- `result` (8-bit): The extracted bitfield, right-aligned with upper bits zero-filled

The extraction formula is:
```
result = (data >> start) & ((1 << (width_m1 + 1)) - 1)
```

First, the data is right-shifted by `start` positions to bring the field to bit 0. Then a mask of `(width_m1 + 1)` ones is applied to isolate only the desired number of bits.

## Examples

- `data=8'hFF, start=2, width_m1=2`: Extract 3 bits starting at bit 2 -> `(0xFF >> 2) & 0x07 = 0x07`
- `data=8'hA5, start=0, width_m1=3`: Extract lower 4 bits -> `0xA5 & 0x0F = 0x05`
- `data=8'hA5, start=4, width_m1=3`: Extract upper 4 bits -> `(0xA5 >> 4) & 0x0F = 0x0A`
- `data=8'hC3, start=1, width_m1=0`: Extract 1 bit at position 1 -> `(0xC3 >> 1) & 0x01 = 0x01`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- If the field extends beyond bit 7 of data, the bits that fall outside are treated as zero (natural behavior of right-shifting an 8-bit value)
