# Problem 202: Moore FSM: 3-bit Pattern Lock

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a Moore FSM that implements a combination lock. The lock expects a specific sequence of three 2-bit key inputs: first `2'b01`, then `2'b10`, then `2'b11`. When all three keys are entered correctly in order, the `unlocked` output goes high and stays high until the system is reset. Any wrong key input at any stage resets the FSM back to the initial (locked) state.

## Module Interface

```verilog
module pattern_lock(
    input clk, input rst, input [1:0] key_in, output unlocked
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `key_in[1:0]`: 2-bit key input

**Outputs:**
- `unlocked`: 1-bit output, high when the correct sequence has been entered

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the FSM resets to the locked state and `unlocked` goes low.
  - In the initial state (LOCKED), if `key_in == 2'b01`, advance to the next state (KEY1_OK). Any other value stays in LOCKED.
  - In KEY1_OK state, if `key_in == 2'b10`, advance to KEY2_OK. Any other value returns to LOCKED.
  - In KEY2_OK state, if `key_in == 2'b11`, advance to UNLOCKED. Any other value returns to LOCKED.
  - In UNLOCKED state, `unlocked` is asserted high and the FSM remains in UNLOCKED until `rst`.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
