# Problem 122: 8-bit Ones Complement

## Description

Implement an 8-bit ones complement circuit. The ones complement of a binary number is obtained by inverting (flipping) every bit.

## Module Interface

```verilog
module ones_comp_8(
    input [7:0] in_val,
    output [7:0] out_val
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `in_val` (8-bit): Input value

**Outputs:**
- `out_val` (8-bit): Ones complement of the input (bitwise NOT)

**Operation:**
- `out_val = ~in_val`
- Each bit of the output is the logical inverse of the corresponding input bit

## Examples

| in_val | out_val |
|--------|---------|
| 0x00   | 0xFF    |
| 0xFF   | 0x00    |
| 0xAA   | 0x55    |
| 0x55   | 0xAA    |
| 0x0F   | 0xF0    |
| 0x80   | 0x7F    |
| 0x01   | 0xFE    |

## Notes

- This is a purely combinational circuit
- The ones complement is also known as bitwise inversion or bitwise NOT
- Applying ones complement twice returns the original value
