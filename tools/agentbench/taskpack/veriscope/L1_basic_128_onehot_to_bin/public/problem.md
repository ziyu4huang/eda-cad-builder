# Problem 128: 16-bit One-Hot to Binary Encoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Design a combinational circuit that converts a 16-bit one-hot encoded input to a 4-bit binary output representing the position of the set bit. The circuit should also produce a validity signal indicating whether the input is a valid one-hot encoding (exactly one bit set).

## Module Interface

```verilog
module onehot_to_bin(
    input [15:0] onehot,
    output [3:0] bin_out,
    output valid
);
```

## Specification

**Inputs:**
- `onehot` (16-bit): One-hot encoded input

**Outputs:**
- `bin_out` (4-bit): Binary position of the set bit (0-15)
- `valid` (1-bit): High if the input is a valid one-hot encoding (exactly one bit set)

**Behavior:**
- If exactly one bit is set in `onehot`, `bin_out` outputs the position of that bit and `valid` is 1
- If no bits are set (input is 0x0000), `valid` is 0 and `bin_out` is don't-care (0 is acceptable)
- If multiple bits are set, `valid` is 0 and `bin_out` is don't-care (0 is acceptable)

## Examples

| onehot (hex) | bin_out | valid |
|-------------|---------|-------|
| 0x0001      | 0       | 1     |
| 0x0002      | 1       | 1     |
| 0x0080      | 7       | 1     |
| 0x8000      | 15      | 1     |
| 0x0000      | x       | 0     |
| 0x0003      | x       | 0     |
| 0xFFFF      | x       | 0     |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- When `valid` is 0, the value of `bin_out` is not checked by the testbench (output 0 is acceptable)
