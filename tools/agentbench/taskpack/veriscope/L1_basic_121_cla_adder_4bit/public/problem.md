# Problem 121: 4-bit Carry Lookahead Adder

## Description

Implement a 4-bit carry lookahead adder (CLA). Unlike a ripple carry adder where each carry depends on the previous stage, a CLA computes all carries simultaneously using generate (G) and propagate (P) signals, resulting in faster addition.

## Module Interface

```verilog
module cla_adder_4bit(
    input [3:0] a,
    input [3:0] b,
    input cin,
    output [3:0] sum,
    output cout
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `a` (4-bit): First operand
- `b` (4-bit): Second operand
- `cin` (1-bit): Carry input

**Outputs:**
- `sum` (4-bit): Sum result
- `cout` (1-bit): Carry output

**Operation:**

For each bit position i, compute:
- Generate: `g[i] = a[i] & b[i]`
- Propagate: `p[i] = a[i] ^ b[i]`

Carry lookahead equations:
- `c[0] = cin`
- `c[1] = g[0] | (p[0] & c[0])`
- `c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0])`
- `c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c[0])`
- `cout = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0]) | (p[3] & p[2] & p[1] & p[0] & c[0])`

Sum: `sum[i] = p[i] ^ c[i]`

The result should be identical to `{cout, sum} = a + b + cin`.

## Examples

| a    | b    | cin | cout | sum  |
|------|------|-----|------|------|
| 0000 | 0000 | 0   | 0    | 0000 |
| 0001 | 0001 | 0   | 0    | 0010 |
| 1111 | 0001 | 0   | 1    | 0000 |
| 1111 | 1111 | 1   | 1    | 1111 |
| 1010 | 0101 | 0   | 0    | 1111 |

## Notes

- This is a purely combinational circuit
- The CLA approach computes all carries in parallel for faster operation
- The functional result must match a simple `a + b + cin` addition
