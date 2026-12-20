# Problem 218: BCD Stopwatch Counter (0-99)

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design a two-digit BCD stopwatch counter that counts from 00 to 99. The counter has enable and clear controls, and produces a one-cycle overflow pulse when the count wraps from 99 back to 00.

## Module Interface

```verilog
module stopwatch_bcd(
    input clk,
    input rst,
    input enable,
    input clear,
    output reg [3:0] tens,
    output reg [3:0] ones,
    output reg overflow
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high) - resets counter to 00
- `enable`: 1-bit count enable - counter increments only when enable is high
- `clear`: 1-bit synchronous clear - resets counter to 00 (softer than rst)

**Outputs:**
- `tens[3:0]`: BCD tens digit (0-9)
- `ones[3:0]`: BCD ones digit (0-9)
- `overflow`: 1-bit pulse, high for exactly one cycle when count wraps from 99 to 00

**Behavior:**
- On `rst`: tens=0, ones=0, overflow=0.
- On `clear` (when not in rst): tens=0, ones=0, overflow=0.
- On `enable` (when not in rst or clear):
  - ones increments from 0 to 9.
  - When ones reaches 9 and increments, ones wraps to 0 and tens increments.
  - When the count is 99 (tens=9, ones=9) and increments, both wrap to 0 and overflow pulses high for one cycle.
  - Overflow is only high during the cycle when 99 wraps to 00; otherwise it is 0.
- When `enable` is low (and no rst/clear): counter holds its value, overflow=0.

## Notes

- This is a sequential circuit (uses clock and reset)
- Use non-blocking assignments (`<=`) in the always block
- BCD counting: each digit only uses values 0-9
- The overflow output is a single-cycle pulse, not a level signal
