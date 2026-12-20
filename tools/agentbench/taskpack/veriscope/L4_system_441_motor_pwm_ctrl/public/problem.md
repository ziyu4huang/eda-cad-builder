# Problem 441: DC Motor PWM Controller with Acceleration Ramp

**Level**: 4 (System Design)
**Category**: system

## Description

Design a DC motor PWM controller that ramps the speed up or down to match a target speed, preventing sudden changes. The controller generates a PWM output whose duty cycle is proportional to the current speed.

## Module Interface

```verilog
module motor_pwm_ctrl(
    input clk,
    input rst,
    input [7:0] target_speed,
    input [3:0] ramp_rate,
    input enable,
    output reg pwm_out,
    output reg [7:0] current_speed
);
```

## Specification

### Speed Ramping

The controller maintains an internal `current_speed` register (8-bit unsigned, 0-255). The target is set by `target_speed`.

Every 256 clock cycles (one PWM period), the controller updates `current_speed`:
- If `current_speed` < `target_speed`: increment by `ramp_rate` (but do not exceed `target_speed`). If adding `ramp_rate` would exceed `target_speed`, set `current_speed` = `target_speed`.
- If `current_speed` > `target_speed`: decrement by `ramp_rate` (but do not go below `target_speed`). If subtracting `ramp_rate` would go below `target_speed`, set `current_speed` = `target_speed`.
- If `current_speed` == `target_speed`: no change.

If `ramp_rate` = 0, the speed does not change (remains at current value).

### PWM Generation

The controller uses an 8-bit free-running counter that increments every clock cycle and wraps from 255 to 0. This counter defines the PWM period (256 clocks).

- `pwm_out` = 1 when `pwm_counter` < `current_speed`.
- `pwm_out` = 0 when `pwm_counter` >= `current_speed`.

This produces a PWM signal with duty cycle = `current_speed` / 256.
- `current_speed` = 0: duty cycle = 0% (always low).
- `current_speed` = 255: duty cycle = 255/256 (almost always high).

### Enable

When `enable` = 0:
- `pwm_out` is forced to 0.
- `current_speed` ramps down to 0 at the given `ramp_rate` (as if `target_speed` = 0).
- The PWM counter continues running.

When `enable` = 1:
- Normal operation as described above.

### Reset

On reset: `current_speed` = 0, `pwm_out` = 0, PWM counter = 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
