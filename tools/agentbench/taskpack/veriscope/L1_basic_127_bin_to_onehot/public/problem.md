# Problem 127: 4-bit Binary to One-Hot Decoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Design a combinational circuit that converts a 4-bit binary input into a 16-bit one-hot encoded output. Exactly one bit of the output should be set high, corresponding to the position indicated by the binary input.

## Module Interface

```verilog
module bin_to_onehot(
    input [3:0] bin_in,
    output [15:0] onehot
);
```

## Specification

**Inputs:**
- `bin_in` (4-bit): Binary input value (0 to 15)

**Outputs:**
- `onehot` (16-bit): One-hot encoded output

**Behavior:**
- The output bit at position `bin_in` is set to 1, all other bits are 0
- `onehot = 1 << bin_in`
- For example, if `bin_in = 3`, then `onehot = 16'b0000_0000_0000_1000`

## Examples

| bin_in | onehot (hex) | onehot (binary)          |
|--------|-------------|--------------------------|
| 0      | 0x0001      | 0000_0000_0000_0001      |
| 1      | 0x0002      | 0000_0000_0000_0010      |
| 5      | 0x0020      | 0000_0000_0010_0000      |
| 10     | 0x0400      | 0000_0100_0000_0000      |
| 15     | 0x8000      | 1000_0000_0000_0000      |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Exactly one bit of the output is always set
