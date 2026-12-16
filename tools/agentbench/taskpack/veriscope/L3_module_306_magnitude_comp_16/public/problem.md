# Problem 306: 16-Bit Magnitude Comparator

**Level**: 3 (Module Design)
**Category**: comparison

## Description

Design a 16-bit unsigned magnitude comparator that compares two 16-bit unsigned numbers and produces three mutually exclusive output signals indicating the relationship between them.

## Module Interface

```verilog
module mag_comp_16(
    input  [15:0] a,
    input  [15:0] b,
    output        gt,
    output        eq,
    output        lt
);
```

## Specification

- `gt` (greater than): Asserted (`1`) when `a > b` (unsigned comparison).
- `eq` (equal): Asserted (`1`) when `a == b`.
- `lt` (less than): Asserted (`1`) when `a < b` (unsigned comparison).
- Exactly one of `gt`, `eq`, `lt` is asserted at any time (mutually exclusive).
- This is a purely combinational circuit (no clock or reset).
- The comparator must operate bit-by-bit from the MSB down. Compare corresponding bits starting from bit 15. The first bit position where `a` and `b` differ determines the result. If no bits differ, the numbers are equal.

## Example

- `a = 16'hFFFF`, `b = 16'h0000` -> `gt=1, eq=0, lt=0`
- `a = 16'h1234`, `b = 16'h1234` -> `gt=0, eq=1, lt=0`
- `a = 16'h0001`, `b = 16'hFFFF` -> `gt=0, eq=0, lt=1`
