# Problem 330: 5-Input 8-Bit Median Filter

**Level**: 3 (Module Design)
**Category**: dsp

## Description

Design a combinational 5-input 8-bit median filter. Given 5 unsigned 8-bit inputs, the module outputs the median (middle) value.

## Module Interface

```verilog
module median_filter_5(
    input [7:0] in0,
    input [7:0] in1,
    input [7:0] in2,
    input [7:0] in3,
    input [7:0] in4,
    output [7:0] median
);
```

## Specification

### Functionality
- The module takes 5 unsigned 8-bit inputs.
- It outputs the median value (the 3rd-smallest when sorted in ascending order).
- For example, if inputs are {10, 30, 20, 50, 40}, the sorted order is {10, 20, 30, 40, 50}, and the median is 30.

### Implementation Approach
- Use a sorting network to find the median. A full sort is not required; only enough comparisons to determine the 3rd element.
- A compare-and-swap primitive takes two values and outputs them in order (min, max).

### Compare-and-Swap
The basic building block is:
```
if (a > b) then swap(a, b)
// After: a <= b (a is min, b is max)
```

### Sorting Network for 5-Input Median
A suitable sorting network uses the following sequence of compare-and-swap operations to fully sort 5 elements (Bose-Nelson or similar), from which the median (element at position 2) is extracted:

Stage 1: swap(0,1), swap(3,4)
Stage 2: swap(2,4)
Stage 3: swap(2,3), swap(1,4)
Stage 4: swap(0,3)
Stage 5: swap(0,2), swap(1,3)
Stage 6: swap(1,2)

After these operations, elements are sorted in ascending order. The median is at position 2.

### Edge Cases
- All inputs equal: median equals that value.
- Inputs in ascending or descending order.
- Multiple inputs with the same value.

## Timing

- Purely combinational (no clock input).
