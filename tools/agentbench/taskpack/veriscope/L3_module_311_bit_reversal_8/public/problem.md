# Problem 311: 8-bit Bit Reversal

**Level**: 3 (Module Design)
**Category**: combinational

## Description

Design a purely combinational circuit that reverses the bit order of an 8-bit input.

## Module Interface

```verilog
module bit_reversal_8(
    input [7:0] in,
    output [7:0] out
);
```

## Specification

The output bit `out[i]` equals input bit `in[7-i]`:
- `out[0] = in[7]`
- `out[1] = in[6]`
- `out[2] = in[5]`
- `out[3] = in[4]`
- `out[4] = in[3]`
- `out[5] = in[2]`
- `out[6] = in[1]`
- `out[7] = in[0]`

### Examples

| Input (hex) | Input (binary) | Output (binary) | Output (hex) |
|-------------|----------------|-----------------|--------------|
| 0x00        | 00000000       | 00000000        | 0x00         |
| 0xFF        | 11111111       | 11111111        | 0xFF         |
| 0x01        | 00000001       | 10000000        | 0x80         |
| 0x80        | 10000000       | 00000001        | 0x01         |
| 0xA5        | 10100101       | 10100101        | 0xA5         |
| 0x0F        | 00001111       | 11110000        | 0xF0         |

## Design Notes

- This is a purely combinational circuit with no clock or reset.
- The circuit can be implemented with simple wire assignments.
