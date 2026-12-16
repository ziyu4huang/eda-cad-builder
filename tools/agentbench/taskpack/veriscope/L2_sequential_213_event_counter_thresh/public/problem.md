# Problem 213: Event Counter with Threshold

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design an 8-bit event counter that counts occurrences of an input event signal and asserts an exceeded flag when the count reaches or exceeds a programmable threshold. The counter saturates at 255 to prevent wraparound.

## Module Interface

```verilog
module event_counter_thresh(
    input clk, input rst, input event_in, input [7:0] threshold,
    output [7:0] count, output exceeded
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `event_in`: 1-bit event signal (count increments when high)
- `threshold[7:0]`: 8-bit programmable threshold value

**Outputs:**
- `count[7:0]`: 8-bit current event count
- `exceeded`: 1-bit flag, high when count >= threshold

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `count` resets to 0.
  - Else if `event_in` is high and `count` < 255, `count` increments by 1.
  - Otherwise, `count` holds its current value.
- `exceeded` is a combinational output: `exceeded = (count >= threshold)`.
- The counter saturates at 255 (does not wrap around).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The exceeded output is combinational, not registered
- Follow standard synchronous design practices
