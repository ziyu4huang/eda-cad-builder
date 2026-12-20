# Problem 203: Duty Cycle Measurement

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design a circuit that measures the duty cycle of an input signal by counting the number of clock cycles the signal spends high and low during one complete period. A period is defined as the interval from one rising edge of `signal_in` to the next rising edge. When a full period has been measured, the `period_done` output pulses high for one clock cycle and the counts are available on the outputs.

## Module Interface

```verilog
module duty_cycle_meas(
    input clk, input rst, input signal_in,
    output [7:0] high_count, output [7:0] low_count, output period_done
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `signal_in`: 1-bit input signal to measure

**Outputs:**
- `high_count[7:0]`: Number of clock cycles `signal_in` was high during the last measured period
- `low_count[7:0]`: Number of clock cycles `signal_in` was low during the last measured period
- `period_done`: 1-bit output, pulses high for one clock cycle when a full period measurement is complete

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, all counters and outputs reset to zero.
  - The circuit detects rising edges of `signal_in` (transition from 0 to 1).
  - Between the first rising edge and the second rising edge, it counts how many cycles `signal_in` is high and how many cycles it is low.
  - When the second rising edge is detected, `period_done` pulses for one cycle, `high_count` and `low_count` hold the measured values, and a new measurement period begins.
  - Before the first rising edge after reset, `period_done` remains low.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
- The measurement is based on the system clock, not the signal frequency
