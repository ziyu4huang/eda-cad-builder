# Problem 243: One-Hot State Machine (4-state)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a 4-state finite state machine using one-hot encoding. The machine has four states: S0=4'b0001, S1=4'b0010, S2=4'b0100, S3=4'b1000. The `go` signal advances the state forward (S0->S1->S2->S3->S0), while the `back` signal moves to the previous state (S0->S3->S2->S1->S0). The `go` signal has priority over `back` when both are asserted.

## Module Interface

```verilog
module one_hot_fsm_4(
    input clk, input rst, input go, input back,
    output [3:0] state
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `go`: 1-bit signal to advance to next state
- `back`: 1-bit signal to go to previous state

**Outputs:**
- `state[3:0]`: 4-bit one-hot encoded current state

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: state <= 4'b0001 (S0)
  - Else if `go` is high: advance to next state (S0->S1->S2->S3->S0)
  - Else if `back` is high: go to previous state (S0->S3->S2->S1->S0)
  - Else: state holds
- `go` has priority over `back` when both are asserted simultaneously
- States wrap around in both directions

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- One-hot encoding: exactly one bit is high in each state
- Follow standard synchronous design practices
