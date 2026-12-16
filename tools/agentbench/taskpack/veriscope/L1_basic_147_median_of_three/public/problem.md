# Problem 147: 8-bit Median of Three

**Level**: 1 (Basic Combinational Logic)
**Category**: comparators

## Description

Implement a combinational module that takes three 8-bit unsigned inputs and outputs the median (middle) value. Given three values, the median is the one that is neither the maximum nor the minimum. When two or more values are equal, the median is the repeated value.

## Module Interface

```verilog
module median_of_three(
    input [7:0] a,
    input [7:0] b,
    input [7:0] c,
    output [7:0] median
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `a` (8-bit): First unsigned value
- `b` (8-bit): Second unsigned value
- `c` (8-bit): Third unsigned value

**Outputs:**
- `median` (8-bit): The median (middle) value of the three inputs

The median can be computed using nested comparisons:
- If `a > b`: median is `b` if `b > c`, else `c` if `a > c`, else `a`
- If `a <= b`: median is `a` if `a > c`, else `c` if `b > c`, else `b`

## Examples

- `a=10, b=20, c=30`: `median=20`
- `a=30, b=10, c=20`: `median=20`
- `a=5, b=5, c=5`: `median=5`
- `a=0, b=255, c=127`: `median=127`
- `a=10, b=10, c=20`: `median=10`

## Notes

- This is a purely combinational circuit
- All inputs are unsigned 8-bit values
- When two or three inputs are equal, the median should be the duplicated value
