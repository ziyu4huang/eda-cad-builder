# Problem 118: Bit Interleaver

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Implement a bit interleaver that takes two 8-bit inputs and produces a 16-bit output by interleaving their bits. Bits from input `a` occupy the odd positions (15, 13, 11, ..., 1) and bits from input `b` occupy the even positions (14, 12, 10, ..., 0) in the output.

## Module Interface

```verilog
module bit_interleave(
    input [7:0] a,
    input [7:0] b,
    output [15:0] result
);
```

## Specification

**Inputs:**
- `a` (8-bit): First input value
- `b` (8-bit): Second input value

**Outputs:**
- `result` (16-bit): Interleaved output

The interleaving pattern is:
```
result[15] = a[7], result[14] = b[7]
result[13] = a[6], result[12] = b[6]
result[11] = a[5], result[10] = b[5]
result[9]  = a[4], result[8]  = b[4]
result[7]  = a[3], result[6]  = b[3]
result[5]  = a[2], result[4]  = b[2]
result[3]  = a[1], result[2]  = b[1]
result[1]  = a[0], result[0]  = b[0]
```

## Examples

- `a = 8'hFF, b = 8'h00`: `result = 16'hAAAA`
- `a = 8'h00, b = 8'hFF`: `result = 16'h5555`
- `a = 8'hFF, b = 8'hFF`: `result = 16'hFFFF`
- `a = 8'h00, b = 8'h00`: `result = 16'h0000`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
