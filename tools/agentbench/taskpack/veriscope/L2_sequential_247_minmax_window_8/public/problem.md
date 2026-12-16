# Problem 247: Min/Max Tracker with Window (Last 8 Samples)

**Level**: 2 (Sequential Logic)
**Category**: arithmetic_sequential

## Description

Design a circuit that tracks the minimum and maximum values over a sliding window of the last 8 valid input samples. The circuit uses a circular buffer to store samples and recalculates min/max from all buffer entries whenever a new sample arrives.

## Module Interface

```verilog
module minmax_window_8(
    input clk, input rst,
    input [7:0] data_in, input valid,
    output [7:0] min_val, output [7:0] max_val
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit input data sample
- `valid`: 1-bit signal indicating data_in is valid

**Outputs:**
- `min_val[7:0]`: 8-bit minimum value among the last 8 samples in the buffer
- `max_val[7:0]`: 8-bit maximum value among the last 8 samples in the buffer

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: all 8 buffer entries <= 0, write pointer <= 0, min_val <= 0, max_val <= 0
  - Else if `valid` is high:
    - Store data_in into the circular buffer at the current write pointer
    - Advance write pointer (mod 8)
    - Recalculate min_val and max_val from all 8 buffer entries
- When valid is low: min_val and max_val hold their previous values
- After reset, all buffer entries are 0, so min_val=0 and max_val=0 until new samples are written

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The buffer always contains 8 entries (initialized to 0 on reset)
- Min/max are computed over all 8 entries, including zero-initialized entries before the buffer is full
- Follow standard synchronous design practices
