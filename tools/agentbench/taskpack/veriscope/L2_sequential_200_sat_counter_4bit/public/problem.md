# Problem 200: 4-bit Up/Down Saturating Counter

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design a 4-bit saturating counter with separate up and down control inputs. Unlike a wrapping counter, a saturating counter clamps at its maximum value (15) when counting up and at its minimum value (0) when counting down, rather than wrapping around.

## Module Interface

```verilog
module sat_counter_4bit(
    input clk, input rst, input up, input down, output [3:0] count
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `up`: 1-bit count up control (active high)
- `down`: 1-bit count down control (active high)

**Outputs:**
- `count[3:0]`: 4-bit counter output

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `count` resets to `4'd0`.
  - Else if `up` is high and `down` is low, `count` increments by 1, saturating at 15 (if `count == 15`, it stays at 15).
  - Else if `down` is high and `up` is low, `count` decrements by 1, saturating at 0 (if `count == 0`, it stays at 0).
  - Else if both `up` and `down` are high, `count` holds its current value (no change).
  - Else (both low), `count` holds its current value.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Saturation means the counter never wraps; it stays at the boundary
- When both up and down are asserted simultaneously, the counter holds
- Follow standard synchronous design practices
