# Problem 293: PWM Generator with Configurable Frequency

**Level**: 3 (Module Design)
**Category**: peripheral

## Problem Description

Implement a programmable PWM (Pulse Width Modulation) generator with configurable period and duty cycle.

## Module Interface

```verilog
module pwm_gen_config(
    input clk,
    input rst,
    input enable,
    input [7:0] period,
    input [7:0] duty,
    output reg pwm_out
);
```

## Specification

- An internal counter counts from 0 to `period - 1`, then wraps back to 0.
- `pwm_out` = 1 when `counter < duty`, otherwise 0.
- If `duty >= period`, `pwm_out` is always HIGH (100% duty cycle).
- If `duty == 0`, `pwm_out` is always LOW (0% duty cycle).
- If `period == 0`, `pwm_out` is LOW (treated as disabled).
- When `enable` is LOW, the counter holds at 0 and `pwm_out` is LOW.
- When `enable` transitions HIGH, the counter begins counting from 0.
- Active-high synchronous reset: counter resets to 0, `pwm_out` = 0.

## Requirements

- Use Verilog-2005 only (no SystemVerilog).
- Synchronous design clocked on `posedge clk`.
