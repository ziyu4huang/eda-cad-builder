# Problem 245: Pulse Width Modulation with Dead Time

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design a complementary PWM generator with configurable dead time. A free-running 8-bit counter generates two complementary PWM outputs with a dead time zone where both outputs are low, preventing shoot-through in half-bridge circuits.

## Module Interface

```verilog
module pwm_dead_time(
    input clk, input rst,
    input [7:0] duty, input [3:0] dead_time,
    output pwm_high, output pwm_low
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `duty[7:0]`: 8-bit duty cycle threshold
- `dead_time[3:0]`: 4-bit dead time value (applied to both edges)

**Outputs:**
- `pwm_high`: 1-bit PWM high-side output
- `pwm_low`: 1-bit PWM low-side output (complementary with dead time)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: counter <= 0
  - Else: counter <= counter + 1 (free-running, wraps at 255->0)
- PWM outputs (combinational from registered counter):
  - `pwm_high` = 1 when counter < (duty - dead_time), with saturation (if duty <= dead_time, pwm_high is always 0)
  - `pwm_low` = 1 when counter >= (duty + dead_time), with saturation (if duty + dead_time > 255, pwm_low is always 0)
  - Both outputs are 0 during the dead time zone around the duty threshold
- Key constraint: pwm_high and pwm_low must never both be 1 simultaneously

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The dead time creates a guard band around the duty cycle transition point
- Use saturating arithmetic to handle edge cases where duty +/- dead_time overflows
- Follow standard synchronous design practices
