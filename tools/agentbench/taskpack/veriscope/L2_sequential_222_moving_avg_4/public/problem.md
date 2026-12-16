# Problem 222: 8-bit Moving Average Filter (4-sample)

**Level**: 2 (Sequential Logic)
**Category**: arithmetic_sequential

## Description

Design an 8-bit moving average filter that computes the average of the last 4 valid samples using a sliding window. The output is the integer division (truncation) of the sum of the 4 samples divided by 4.

## Module Interface

```verilog
module moving_avg_4(
    input clk, input rst, input [7:0] data_in, input valid, output [7:0] avg_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit input data sample
- `valid`: 1-bit input indicating a new valid sample

**Outputs:**
- `avg_out[7:0]`: 8-bit averaged output (sum of 4 samples / 4, integer division)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, all four stored samples are cleared to 0 and `avg_out` becomes 0.
  - If `valid` is high, shift in the new sample: the oldest sample is discarded, the new sample enters the window, and the output is updated.
  - If `valid` is low, the output holds its current value.
- The average is computed as: `avg_out = (sample[0] + sample[1] + sample[2] + sample[3]) / 4` using integer division (right shift by 2).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The internal sum can be up to 4 * 255 = 1020, so use a 10-bit register for the sum
- Follow standard synchronous design practices
