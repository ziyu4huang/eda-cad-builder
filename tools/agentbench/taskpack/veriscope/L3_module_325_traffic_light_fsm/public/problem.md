# Problem 325: Traffic Light Controller FSM

**Level**: 3 (Module Design)
**Category**: fsm

## Description

Design a traffic light controller FSM that manages two directions (North-South and East-West) with configurable green durations.

## Module Interface

```verilog
module traffic_light_ctrl(
    input clk,
    input rst,
    input [3:0] ns_green_time,
    input [3:0] ew_green_time,
    output reg [1:0] ns_light,
    output reg [1:0] ew_light
);
```

## Specification

### Light Encoding
- `2'b00` = Red
- `2'b01` = Yellow
- `2'b10` = Green

### State Sequence
The FSM cycles through 4 states:
1. **NS_GREEN**: NS direction is green, EW is red. Duration: `ns_green_time` clock cycles.
2. **NS_YELLOW**: NS direction is yellow, EW is red. Duration: 2 clock cycles (fixed).
3. **EW_GREEN**: EW direction is green, NS is red. Duration: `ew_green_time` clock cycles.
4. **EW_YELLOW**: EW direction is yellow, NS is red. Duration: 2 clock cycles (fixed).
5. Then returns to NS_GREEN.

### Timing Details
- An internal counter counts from 1 up to the target duration. The counter starts at 1 when entering a new state. When the counter equals the target duration, the FSM transitions to the next state on the following clock edge.
- For example, if `ns_green_time` = 3, NS stays green for 3 clock cycles (counter = 1, 2, 3), then transitions to NS_YELLOW.
- The green time inputs (`ns_green_time` / `ew_green_time`) are sampled combinationally each cycle. The value at the time the counter comparison is evaluated determines the transition.
- Minimum green time is 1. If the green time input is 0, treat it as 1.

### Reset
- Synchronous active-high reset.
- On reset: NS_GREEN state, counter = 1, `ns_light` = Green (2'b10), `ew_light` = Red (2'b00).
- After reset is released, the first clock cycle begins the NS green phase with counter = 1.

## Timing

- All operations are synchronous to the rising edge of `clk`.
