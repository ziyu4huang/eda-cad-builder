# Problem 223: Peak Detector (8-bit)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design an 8-bit peak detector that identifies local peaks in a data stream. A local peak occurs when the data was rising and then begins to fall. The detector tracks whether the data is rising or falling and signals when a transition from rising to falling occurs.

## Module Interface

```verilog
module peak_detector(
    input clk, input rst, input [7:0] data_in, input valid,
    output [7:0] peak_val, output peak_detected
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit input data stream
- `valid`: 1-bit input indicating valid data

**Outputs:**
- `peak_val[7:0]`: 8-bit value of the most recently detected peak
- `peak_detected`: 1-bit pulse (high for one cycle) when a new peak is detected

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, all internal state resets: `peak_val` = 0, `peak_detected` = 0, direction = idle.
  - If `valid` is high:
    - Track the previous sample value.
    - Track direction: rising (current > previous) or falling (current < previous).
    - When direction transitions from rising to falling, the previous value was a local peak: assert `peak_detected` for one cycle and update `peak_val` to the previous value.
    - `peak_detected` is high for exactly one clock cycle per detected peak.
  - If `valid` is low, `peak_detected` is cleared to 0 (no detection without valid data).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Equal consecutive values do not change the rising/falling direction
- Follow standard synchronous design practices
