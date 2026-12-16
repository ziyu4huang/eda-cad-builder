# Problem 144: 16-bit Bit Reversal

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Implement a module that reverses the order of all 16 bits in a 16-bit input. Bit 0 of the input becomes bit 15 of the output, bit 1 becomes bit 14, and so on.

## Module Interface

```verilog
module bit_reverse_16(
    input [15:0] data,
    output [15:0] reversed
);
```

## Specification

**Inputs:**
- `data` (16-bit): The input value whose bits are to be reversed

**Outputs:**
- `reversed` (16-bit): The bit-reversed result

For each bit position i (0 to 15): `reversed[i] = data[15-i]`.

## Examples

- `data = 16'h0000`: `reversed = 16'h0000` (all zeros remain all zeros)
- `data = 16'hFFFF`: `reversed = 16'hFFFF` (all ones remain all ones)
- `data = 16'h0001`: `reversed = 16'h8000` (LSB becomes MSB)
- `data = 16'h8000`: `reversed = 16'h0001` (MSB becomes LSB)
- `data = 16'h00FF`: `reversed = 16'hFF00` (lower byte reverses to upper byte mirror)
- `data = 16'hAAAA`: `reversed = 16'h5555` (alternating pattern reverses)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Bit reversal is commonly used in FFT algorithms and communication protocols
