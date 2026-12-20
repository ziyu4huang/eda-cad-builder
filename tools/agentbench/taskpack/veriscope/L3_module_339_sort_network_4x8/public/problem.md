# Problem 339: 4-Input 8-bit Sorting Network

**Level**: 3 (Module Design)
**Category**: combinational

## Description

Design a combinational sorting network that sorts four 8-bit unsigned inputs in ascending order. The network uses compare-and-swap elements to sort the inputs without any clock.

## Module Interface

```verilog
module sort_network_4x8(
    input  [7:0] in0,
    input  [7:0] in1,
    input  [7:0] in2,
    input  [7:0] in3,
    output [7:0] out0,
    output [7:0] out1,
    output [7:0] out2,
    output [7:0] out3
);
```

## Specification

- This is a purely combinational circuit (no clock or reset).
- Inputs `in0`, `in1`, `in2`, `in3` are four unsigned 8-bit values.
- Outputs `out0` through `out3` contain the same four values sorted in ascending order: `out0 <= out1 <= out2 <= out3`.
- `out0` is the minimum and `out3` is the maximum.
- The sorting network should use compare-and-swap operations. A compare-and-swap takes two values and outputs them in order (smaller first, larger second).
- A standard 4-input sorting network can be implemented with 5 compare-and-swap stages:
  1. Compare-swap (in0, in1) and (in2, in3)
  2. Compare-swap (in0, in2) and (in1, in3)
  3. Compare-swap (in1, in2)
- All four outputs must always be a permutation of the four inputs.

## Timing

- All operations are purely combinational.
