# Sequence Detector (101)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Problem Description

Moore FSM to detect sequence '101'

## Module Interface

```verilog
module sequence_detector_101(
    input clk, input rst, input in, output detected
);
```

## Specifications

**Inputs:**
- `clk`: 1-bit input
- `rst`: 1-bit input
- `in`: 1-bit input

**Outputs:**
- `detected`: 1-bit output

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Follow standard synchronous design practices
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
