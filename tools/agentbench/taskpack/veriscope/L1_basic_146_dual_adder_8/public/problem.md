# Problem 146: Dual 8-bit Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Implement a module containing two independent 8-bit unsigned adders. Each adder takes two 8-bit inputs and produces a 9-bit output that includes the carry bit as the MSB. The two adders must operate independently -- changing one pair of inputs must not affect the other adder's output.

## Module Interface

```verilog
module dual_adder_8(
    input [7:0] a1,
    input [7:0] b1,
    input [7:0] a2,
    input [7:0] b2,
    output [8:0] sum1,
    output [8:0] sum2
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `a1` (8-bit): First operand for adder 1
- `b1` (8-bit): Second operand for adder 1
- `a2` (8-bit): First operand for adder 2
- `b2` (8-bit): Second operand for adder 2

**Outputs:**
- `sum1` (9-bit): Result of a1 + b1, including carry in bit [8]
- `sum2` (9-bit): Result of a2 + b2, including carry in bit [8]

The two adders are completely independent. `sum1 = a1 + b1` and `sum2 = a2 + b2`.

## Examples

- `a1=0, b1=0, a2=0, b2=0`: `sum1=0, sum2=0`
- `a1=255, b1=1, a2=0, b2=0`: `sum1=256 (9'h100), sum2=0`
- `a1=255, b1=255, a2=128, b2=128`: `sum1=510 (9'h1FE), sum2=256 (9'h100)`
- `a1=100, b1=50, a2=200, b2=55`: `sum1=150, sum2=255`

## Notes

- This is a purely combinational circuit
- The 9-bit output naturally accommodates the carry without a separate carry output
- The two adder paths must be independent of each other
