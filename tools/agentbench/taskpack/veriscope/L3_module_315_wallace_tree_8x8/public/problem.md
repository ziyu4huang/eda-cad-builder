# Problem 315: 8x8 Unsigned Wallace Tree Multiplier

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design an 8-bit by 8-bit unsigned combinational multiplier using the Wallace tree architecture. The Wallace tree reduces the partial products using a tree of carry-save adders (CSAs) to minimize the critical path delay, then a final ripple or carry-propagate addition produces the result.

## Module Interface

```verilog
module wallace_tree_8x8(
    input  [7:0] a,
    input  [7:0] b,
    output [15:0] product
);
```

## Specification

- The multiplier is purely combinational (no clock).
- Inputs `a` and `b` are 8-bit unsigned values.
- Output `product` is a 16-bit unsigned result equal to `a * b`.
- The implementation must use a Wallace tree reduction approach:
  1. Generate all 8 rows of partial products (each row is `a` ANDed with one bit of `b`, shifted appropriately).
  2. Reduce the partial product rows using carry-save adders (full adders and half adders) organized in a tree structure until only two rows remain.
  3. Perform a final addition of the two remaining rows to produce the 16-bit product.
- Each carry-save adder stage takes three input bits at the same bit position and produces a sum bit and a carry bit (shifted left by one position).

## Notes

- A correct Wallace tree for 8x8 multiplication requires multiple reduction stages.
- The final result must match `a * b` for all possible input combinations.
