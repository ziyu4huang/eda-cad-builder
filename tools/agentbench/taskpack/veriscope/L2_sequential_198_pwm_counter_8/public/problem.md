# Problem 198: PWM Counter (8-bit)

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design an 8-bit PWM (Pulse Width Modulation) generator. A free-running 8-bit counter increments every clock cycle, and the PWM output is high when the counter value is less than the duty cycle input. This produces a PWM signal with a duty cycle of `duty/256`.

## Module Interface

```verilog
module pwm_counter_8(
    input clk, input rst, input [7:0] duty, output pwm_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `duty[7:0]`: 8-bit duty cycle value (0 to 255)

**Outputs:**
- `pwm_out`: 1-bit PWM output

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the internal counter resets to `8'h00`.
  - Otherwise, the counter increments by 1 (wraps from 255 to 0).
- `pwm_out` is assigned combinationally: `pwm_out = (counter < duty)`.
- When `duty = 0`, `pwm_out` is always low (0% duty cycle).
- When `duty = 255`, `pwm_out` is high for 255 out of 256 cycles (~99.6%).
- When `duty = 128`, `pwm_out` is high for 128 out of 256 cycles (50%).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks for the counter
- The pwm_out comparison is combinational (use assign or continuous assignment)
- The PWM period is 256 clock cycles
- Follow standard synchronous design practices
