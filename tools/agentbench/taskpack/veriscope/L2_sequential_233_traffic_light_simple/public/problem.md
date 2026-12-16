# Problem 233: Traffic Light Controller (Simple)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a simple traffic light controller implemented as a finite state machine. The light cycles through three states: GREEN for 8 clock cycles, YELLOW for 3 clock cycles, and RED for 10 clock cycles, then repeats. Only one output signal is active at a time. On reset, the controller starts in the RED state.

## Module Interface

```verilog
module traffic_light_simple(
    input clk, input rst, output red, output yellow, output green
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)

**Outputs:**
- `red`: 1-bit output, high during RED state
- `yellow`: 1-bit output, high during YELLOW state
- `green`: 1-bit output, high during GREEN state

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: enter RED state, reset counter.
  - Else: decrement counter. When counter reaches 1, transition to next state and load new counter:
    - RED (10 cycles) -> GREEN (8 cycles) -> YELLOW (3 cycles) -> RED (10 cycles) -> ...
- Only one of red, yellow, green is high at any given time.
- State sequence and durations:
  - RED: 10 clock cycles
  - GREEN: 8 clock cycles
  - YELLOW: 3 clock cycles

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Use a state register and a counter for the duration of each state
- Follow standard synchronous design practices
