# Problem 148: 4-bit Wallace Tree Multiplier

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Implement a 4-bit unsigned multiplier that computes the 8-bit product of two 4-bit unsigned inputs. The problem is named after the Wallace tree multiplier architecture, but any correct implementation that produces the right product is acceptable. The Wallace tree approach generates partial products and then reduces them using carry-save adders in a tree structure, but a simple `*` operator or shift-and-add approach is also valid.

## Module Interface

```verilog
module wallace_mult_4(
    input [3:0] a,
    input [3:0] b,
    output [7:0] product
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `a` (4-bit): First unsigned operand (0 to 15)
- `b` (4-bit): Second unsigned operand (0 to 15)

**Outputs:**
- `product` (8-bit): Unsigned product of a and b (0 to 225)

The product is computed as: `product = a * b`

The maximum product is 15 * 15 = 225, which fits in 8 bits.

## Examples

- `a=0, b=0`: `product=0`
- `a=1, b=1`: `product=1`
- `a=15, b=15`: `product=225`
- `a=3, b=5`: `product=15`
- `a=8, b=8`: `product=64`

## Notes

- This is a purely combinational circuit
- Any implementation approach is acceptable as long as the output is correct
- A Wallace tree reduces partial products using (3,2) and (2,2) counters (full and half adders)
- The 8-bit output is sufficient to hold the maximum result of 225
