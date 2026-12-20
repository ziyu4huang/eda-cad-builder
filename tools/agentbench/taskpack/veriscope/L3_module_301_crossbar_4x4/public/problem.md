# Problem 301: 4x4 Crossbar Switch

**Level**: 3 (Module Design)
**Category**: interconnect

## Description

Design a combinational 4x4 crossbar switch that can route any of 4 data inputs to any of 4 data outputs based on individual select signals.

## Module Interface

```verilog
module crossbar_4x4(
    input  [7:0] data_in0,
    input  [7:0] data_in1,
    input  [7:0] data_in2,
    input  [7:0] data_in3,
    input  [1:0] sel0,
    input  [1:0] sel1,
    input  [1:0] sel2,
    input  [1:0] sel3,
    output [7:0] data_out0,
    output [7:0] data_out1,
    output [7:0] data_out2,
    output [7:0] data_out3
);
```

## Specification

- Each output port has its own 2-bit select signal that chooses which input to route to that output.
- `sel0` selects the source for `data_out0`, `sel1` for `data_out1`, etc.
- Select encoding:
  - `2'b00`: route `data_in0`
  - `2'b01`: route `data_in1`
  - `2'b10`: route `data_in2`
  - `2'b11`: route `data_in3`
- Multiple outputs may select the same input (fan-out is allowed).
- This is a purely combinational circuit (no clock or reset).
