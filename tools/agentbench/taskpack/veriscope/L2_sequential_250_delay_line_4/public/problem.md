# Problem 250: 8-bit Delay Line (N=4 cycles)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design an 8-bit delay line that outputs the input value delayed by exactly 4 clock cycles. This is implemented as a 4-stage pipeline of 8-bit registers. On reset, all stages are cleared to 0.

## Module Interface

```verilog
module delay_line_4(
    input clk, input rst,
    input [7:0] data_in,
    output [7:0] data_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit input data

**Outputs:**
- `data_out[7:0]`: 8-bit output data, delayed by 4 clock cycles from data_in

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: all 4 pipeline stages <= 0
  - Else: stage[0] <= data_in, stage[1] <= stage[0], stage[2] <= stage[1], stage[3] <= stage[2]
- data_out = stage[3] (the output of the 4th stage)
- After reset, data_out = 0 for the first 4 cycles
- The input value at cycle N appears at the output at cycle N+4

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- All 4 stages shift simultaneously on each clock edge
- Follow standard synchronous design practices
