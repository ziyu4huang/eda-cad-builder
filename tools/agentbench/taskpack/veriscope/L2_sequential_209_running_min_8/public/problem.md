# Problem 209: 8-bit Running Minimum Tracker

**Level**: 2 (Sequential Logic)
**Category**: arithmetic_sequential

## Description

Design an 8-bit running minimum tracker that records the smallest value observed in a stream of input data. When a valid sample arrives that is less than the current minimum, the stored minimum is updated.

## Module Interface

```verilog
module running_min_8(
    input clk, input rst, input [7:0] data_in, input valid, output [7:0] min_val
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit data input value
- `valid`: 1-bit strobe indicating data_in is valid this cycle

**Outputs:**
- `min_val[7:0]`: 8-bit current running minimum

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `min_val` resets to 8'd255 (maximum unsigned value).
  - Else if `valid` is high and `data_in < min_val`, then `min_val` is updated to `data_in`.
  - Otherwise, `min_val` holds its current value.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- After reset, min_val starts at 255, meaning any valid input will become the new minimum initially
- Follow standard synchronous design practices
