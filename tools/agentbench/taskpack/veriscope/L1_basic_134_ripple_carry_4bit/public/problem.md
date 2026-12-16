# Problem 134: 4-bit Ripple Carry Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Implement a 4-bit ripple carry adder by chaining full adder logic. The carry output of each bit position ripples into the carry input of the next bit position. You should explicitly implement the full adder logic for each bit rather than using the `+` operator.

## Module Interface

```verilog
module ripple_carry_4bit(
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
- `sum` (4-bit): Sum output
- `cout` (1-bit): Carry output

For each bit position `i` (0 to 3), implement the full adder equations:
- `sum[i] = a[i] ^ b[i] ^ c[i]`
- `c[i+1] = (a[i] & b[i]) | (c[i] & (a[i] ^ b[i]))`

Where `c[0] = cin` and `cout = c[4]`.

## Examples

- `a=4'b0000, b=4'b0000, cin=0`: `sum=4'b0000, cout=0` (0+0+0=0)
- `a=4'b0001, b=4'b0001, cin=0`: `sum=4'b0010, cout=0` (1+1=2)
- `a=4'b1111, b=4'b0001, cin=0`: `sum=4'b0000, cout=1` (15+1=16)
- `a=4'b1111, b=4'b1111, cin=1`: `sum=4'b1111, cout=1` (15+15+1=31)

## Notes

- This is a purely combinational circuit
- Implement using explicit full adder logic (XOR, AND, OR gates), not the `+` operator
- The carry ripples from LSB to MSB through the chain
