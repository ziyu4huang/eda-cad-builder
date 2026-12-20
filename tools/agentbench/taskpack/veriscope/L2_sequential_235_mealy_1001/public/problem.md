# Problem 235: Mealy FSM Sequence Detector "1001"

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a Mealy FSM that detects the bit sequence "1001" on a serial input. The output `detected` should be asserted high for one clock cycle when the sequence is detected. Overlapping detection is allowed, meaning the last bits of one detected sequence can serve as the beginning of the next detection.

## Module Interface

```verilog
module mealy_1001(
    input clk, input rst, input data_in,
    output detected
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in`: 1-bit serial data input

**Outputs:**
- `detected`: 1-bit output, high for one cycle when "1001" is detected

**Behavior:**
- This is a Mealy machine: the output depends on both the current state and the current input.
- States: S0 (idle), S1 (seen "1"), S2 (seen "10"), S3 (seen "100").
- State transitions:
  - S0 + 1 -> S1; S0 + 0 -> S0
  - S1 + 0 -> S2; S1 + 1 -> S1
  - S2 + 0 -> S3; S2 + 1 -> S1
  - S3 + 1 -> S1 (detected=1); S3 + 0 -> S0
- On reset, go to S0 with detected=0.
- Overlapping: after detecting "1001", if the next bit is '0', we are already in S2 (since "1" from detection + "0" = "10"), enabling overlapping sequences.
- Since this is a Mealy machine, `detected` transitions combinationally when `data_in` changes, but the state updates on the clock edge.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The detected output is a Mealy output: it depends on both state and input
- Overlapping detection means "100100" should detect twice at the boundaries
