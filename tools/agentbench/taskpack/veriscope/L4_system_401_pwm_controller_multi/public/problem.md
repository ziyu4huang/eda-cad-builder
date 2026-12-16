# 8-Channel PWM Controller

## Description
Design an 8-channel PWM controller with independently configurable duty cycle and period for each channel. Configuration is done through a memory-mapped register interface.

## Module Interface

```verilog
module pwm_ctrl_8ch (
    input clk,
    input rst,
    input [3:0] addr,
    input [15:0] wdata,
    input we,
    output reg [7:0] pwm_out
);
```

## Register Map

| Address | Register       | Description                        |
|---------|---------------|------------------------------------|
| 4'd0    | DUTY_CH0      | Duty cycle for channel 0 (16-bit)  |
| 4'd1    | DUTY_CH1      | Duty cycle for channel 1           |
| 4'd2    | DUTY_CH2      | Duty cycle for channel 2           |
| 4'd3    | DUTY_CH3      | Duty cycle for channel 3           |
| 4'd4    | DUTY_CH4      | Duty cycle for channel 4           |
| 4'd5    | DUTY_CH5      | Duty cycle for channel 5           |
| 4'd6    | DUTY_CH6      | Duty cycle for channel 6           |
| 4'd7    | DUTY_CH7      | Duty cycle for channel 7           |
| 4'd8    | PERIOD_CH0    | Period for channel 0 (16-bit)      |
| 4'd9    | PERIOD_CH1    | Period for channel 1               |
| 4'd10   | PERIOD_CH2    | Period for channel 2               |
| 4'd11   | PERIOD_CH3    | Period for channel 3               |
| 4'd12   | PERIOD_CH4    | Period for channel 4               |
| 4'd13   | PERIOD_CH5    | Period for channel 5               |
| 4'd14   | PERIOD_CH6    | Period for channel 6               |
| 4'd15   | PERIOD_CH7    | Period for channel 7               |

## Behavior

### Reset
- All duty and period registers are 0.
- All `pwm_out` bits are 0.
- All internal counters are 0.

### Register Write
- When `we` = 1, the value `wdata` is written to the register addressed by `addr`.

### PWM Generation
- Each channel has an independent 16-bit free-running counter.
- Each counter increments by 1 every clock cycle.
- When a channel's counter reaches its period value, the counter resets to 0.
- `pwm_out[i]` = 1 when the channel's counter < duty value.
- `pwm_out[i]` = 0 when the channel's counter >= duty value.
- If period = 0, the counter stays at 0 and the output is 0 (channel disabled).
- If duty >= period (and period > 0), the output is always 1.

### Notes
- Synthesizable Verilog-2005 RTL required.
- Each channel operates completely independently.
- Duty and period updates take effect immediately on the next counter comparison.
