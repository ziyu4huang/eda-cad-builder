# Problem 210: 2-bit Saturating Branch Predictor

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a classic 2-bit saturating counter branch predictor. This is a fundamental component in CPU pipeline design that predicts whether a branch instruction will be taken or not taken, based on recent branch history.

## Module Interface

```verilog
module branch_predictor_2bit(
    input clk, input rst, input update, input taken,
    output prediction, output [1:0] state
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `update`: 1-bit signal indicating the actual branch outcome is available
- `taken`: 1-bit actual branch outcome (1=taken, 0=not-taken), valid when update=1

**Outputs:**
- `prediction`: 1-bit prediction output (1=predict taken, 0=predict not-taken)
- `state[1:0]`: 2-bit current predictor state

**Behavior:**
- States: 2'b00 = strongly not-taken, 2'b01 = weakly not-taken, 2'b10 = weakly taken, 2'b11 = strongly taken
- `prediction` = `state[1]` (MSB determines prediction)
- On `posedge clk`:
  - If `rst` is high, `state` resets to 2'b00 (strongly not-taken).
  - Else if `update` is high:
    - If `taken` is 1: increment state (saturate at 2'b11)
    - If `taken` is 0: decrement state (saturate at 2'b00)
  - Otherwise, `state` holds its current value.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The prediction output is a combinational function of the state register
- Follow standard synchronous design practices
