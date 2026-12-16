# Problem 119: 4x4 Signed Multiplier

## Description

Implement a 4-bit signed multiplier. Both inputs are 4-bit two's complement signed numbers (range -8 to +7), and the output is their 8-bit signed product.

## Module Interface

```verilog
module signed_mult_4x4(
    input [3:0] a,
    input [3:0] b,
    output [7:0] product
);
```

## Specification

- Inputs `a` and `b` are 4-bit signed (two's complement) values, range -8 to +7
- Output `product` is the 8-bit signed product of a and b
- Examples: 3 * 2 = 6, (-1) * 7 = -7, (-8) * (-8) = 64, 7 * 7 = 49
