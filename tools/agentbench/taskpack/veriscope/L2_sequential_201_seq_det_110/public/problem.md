# Problem 201: Sequence Detector FSM (Pattern "110")

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a finite state machine that detects the bit pattern "110" in a serial input stream. The detector should allow overlapping sequences, meaning after detecting "110", it should be ready to detect another overlapping occurrence. The output `detected` should pulse high for exactly one clock cycle when the pattern is found.

## Module Interface

```verilog
module seq_det_110(
    input clk, input rst, input data_in, output detected
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in`: 1-bit serial data input

**Outputs:**
- `detected`: 1-bit output, pulses high for one clock cycle when "110" pattern is detected

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the FSM resets to its initial state and `detected` goes low.
  - Otherwise, the FSM monitors `data_in` for the sequence "1", "1", "0" (received in that order over three consecutive clock cycles).
  - When the full pattern "110" is detected, `detected` is asserted high for one clock cycle.
  - Overlapping detection is allowed. For example, in the stream "1100110", the pattern is detected at the third bit (position of '0' after "11") and again at the seventh bit.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
