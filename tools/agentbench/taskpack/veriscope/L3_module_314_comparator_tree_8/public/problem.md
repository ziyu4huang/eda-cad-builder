# Problem 314: 8-input 8-bit Comparator Tree Minimum Finder

**Level**: 3 (Module Design)
**Category**: comparator

## Description

Design a purely combinational circuit that finds the minimum value among 8 unsigned 8-bit inputs and reports both the minimum value and the index of the input that holds it.

## Module Interface

```verilog
module comp_tree_min8(
    input [7:0] in0,
    input [7:0] in1,
    input [7:0] in2,
    input [7:0] in3,
    input [7:0] in4,
    input [7:0] in5,
    input [7:0] in6,
    input [7:0] in7,
    output [7:0] min_val,
    output [2:0] min_idx
);
```

## Specification

- Compare all 8 unsigned input values and output the smallest value on `min_val`.
- Output the 3-bit index (0-7) of the input with the smallest value on `min_idx`.
- If two or more inputs share the same minimum value, the one with the **lowest index** wins (i.e., `in0` has highest priority, `in7` has lowest).

### Tree Structure

Use a 3-level binary comparator tree:
- **Level 1** (4 comparisons): Compare pairs (in0 vs in1), (in2 vs in3), (in4 vs in5), (in6 vs in7)
- **Level 2** (2 comparisons): Compare winners of Level 1 pairs
- **Level 3** (1 comparison): Compare winners of Level 2 to produce the final minimum

At each comparison, select the smaller value (or the lower-indexed one on ties).

## Design Notes

- This is a purely combinational circuit with no clock or reset.
- All comparisons are unsigned.
