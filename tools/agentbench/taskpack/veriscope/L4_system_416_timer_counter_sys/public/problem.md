# Problem 416: Timer/Counter System with 4 Channels

**Level**: 4 (System Design)
**Category**: system

## Description

Design a timer/counter system with 4 independent channels. Each channel supports count up/down, auto-reload, PWM output, and input capture.

## Module Interface

```verilog
module timer_sys_4ch(
    input clk,
    input rst,
    input [3:0] addr,
    input [15:0] wdata,
    input we,
    output reg [15:0] rdata,
    input [3:0] capture_in,
    output [3:0] pwm_out,
    output [3:0] irq
);
```

## Specification

### Register Map (per channel, channel N uses addr[3:2]=N)

Each channel has 4 registers addressed by `addr[1:0]`:

| addr[1:0] | Register      | Description |
|------------|---------------|-------------|
| 2'b00      | CTRL          | Control register |
| 2'b01      | COUNT         | Current counter value (16-bit) |
| 2'b10      | RELOAD        | Auto-reload/compare value (16-bit) |
| 2'b11      | CAPTURE       | Captured counter value (16-bit, read-only) |

### Control Register (CTRL) Bits
- Bit 0: EN (enable) - 1=timer running, 0=stopped
- Bit 1: DIR (direction) - 0=count up, 1=count down
- Bit 2: AUTO_RELOAD - 1=auto-reload on overflow/underflow, 0=stop on overflow/underflow
- Bit 3: PWM_EN - 1=PWM mode enabled
- Bit 4: CAP_EN - 1=capture on rising edge of capture_in[N]
- Bits [15:5]: reserved, read as 0

### Counter Operation
- When EN=1, the counter increments (DIR=0) or decrements (DIR=1) by 1 each clock cycle.
- Count up: when counter reaches RELOAD value, IRQ fires. If AUTO_RELOAD=1, counter resets to 0. If AUTO_RELOAD=0, EN is cleared (timer stops).
- Count down: when counter reaches 0, IRQ fires. If AUTO_RELOAD=1, counter reloads from RELOAD. If AUTO_RELOAD=0, EN is cleared.

### PWM Mode
- When PWM_EN=1 and EN=1 and DIR=0 (count up mode):
  - `pwm_out[N]` = 1 when COUNT < RELOAD/2 (integer division, i.e., RELOAD >> 1).
  - `pwm_out[N]` = 0 otherwise.
  - This produces a ~50% duty cycle PWM at the reload frequency.
- When PWM_EN=0, `pwm_out[N]` = 0.

### Capture Mode
- When CAP_EN=1, on a rising edge of `capture_in[N]` (detected as a 0-to-1 transition), the current COUNT value is latched into the CAPTURE register.

### IRQ
- `irq[N]` pulses high for one clock cycle when the count-up reaches RELOAD or count-down reaches 0.
- Writing to the COUNT register clears any pending IRQ for that channel (IRQ is only a pulse, not latched).

### Register Access
- Writing to CTRL, COUNT, or RELOAD updates the register immediately.
- Writing to CAPTURE (addr[1:0]=2'b11) has no effect (read-only).
- Reading any register returns its current value. COUNT returns the live counter value.

### Reset
- On reset, all registers are 0, all outputs are 0, timers are stopped.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
