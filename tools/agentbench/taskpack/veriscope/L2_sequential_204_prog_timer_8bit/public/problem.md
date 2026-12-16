# Problem 204: 8-bit Programmable Timer

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design an 8-bit programmable countdown timer. When `start` is pulsed, the timer loads the `period` value and begins counting down by one each clock cycle. While counting, `running` is asserted. When the counter reaches zero, `expired` pulses high for exactly one clock cycle and `running` goes low. If `start` is asserted while the timer is already running, the timer reloads with the current `period` value and restarts.

## Module Interface

```verilog
module prog_timer_8bit(
    input clk, input rst, input start, input [7:0] period,
    output expired, output running
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `start`: 1-bit start pulse (active high, 1-cycle pulse to start/restart timer)
- `period[7:0]`: 8-bit timer period value

**Outputs:**
- `expired`: 1-bit output, pulses high for one clock cycle when the timer reaches zero
- `running`: 1-bit output, high while the timer is counting down

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the timer counter resets to 0, `running` goes low, and `expired` goes low.
  - If `start` is high, load `period` into the counter and set `running` to 1. The timer counts down starting from the next cycle.
  - If `running` is high and counter is greater than 1, decrement the counter by 1.
  - If `running` is high and counter equals 1, set `expired` high for one cycle and set `running` to 0.
  - If `running` is low and `start` is low, `expired` is 0.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- A period of N means the timer runs for N clock cycles after loading
- Follow standard synchronous design practices
