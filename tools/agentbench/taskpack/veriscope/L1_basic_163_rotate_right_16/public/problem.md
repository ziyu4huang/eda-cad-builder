# Problem 163: 16-bit Bitwise Rotate Right

**Level**: 1 (Basic Combinational Logic)
**Category**: shifters

## Description

Design a combinational circuit that performs a circular right rotation on a 16-bit value. The rotation amount is specified by a 4-bit input (0 to 15 positions). Bits that shift out from the right side wrap around to the left side.

## Module Interface

```verilog
module rotate_right_16(
    input [15:0] data,
    input [3:0] n,
    output [15:0] result
);
```

## Specification

**Inputs:**
- `data` (16-bit): The value to rotate
- `n` (4-bit): The number of positions to rotate right (0 to 15)

**Outputs:**
- `result` (16-bit): The rotated result

**Behavior:**
- `result = (data >> n) | (data << (16 - n))`
- When n = 0, the output equals the input
- Bits shifted out from the LSB side appear at the MSB side

## Examples

| data   | n  | result | Notes                              |
|--------|----|--------|------------------------------------|
| 0x0001 | 0  | 0x0001 | No rotation                        |
| 0x0001 | 1  | 0x8000 | LSB wraps to MSB                   |
| 0x0001 | 4  | 0x1000 | Bit 0 moves to bit 12              |
| 0x8000 | 1  | 0x4000 | Normal right shift, no wrap needed |
| 0xABCD | 8  | 0xCDAB | Swap upper and lower bytes         |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Circular rotation is used in cryptographic algorithms and hash functions
