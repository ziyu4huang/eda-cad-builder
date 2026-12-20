# Problem 208: 8-bit Running Maximum Tracker

**Level**: 2 (Sequential Logic)
**Category**: arithmetic_sequential

## Description

Design an 8-bit running maximum tracker that records the largest value observed in a stream of input data. When a valid sample arrives that is greater than the current maximum, the stored maximum is updated.

## Module Interface

```verilog
module running_max_8(
    input clk, input rst, input [7:0] data_in, input valid, output [7:0] max_val
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit data input value
- `valid`: 1-bit strobe indicating data_in is valid this cycle

**Outputs:**
- `max_val[7:0]`: 8-bit current running maximum

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `max_val` resets to 8'd0.
  - Else if `valid` is high and `data_in > max_val`, then `max_val` is updated to `data_in`.
  - Otherwise, `max_val` holds its current value.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- After reset, max_val starts at 0, meaning any positive valid input will become the new maximum
- Follow standard synchronous design practices
