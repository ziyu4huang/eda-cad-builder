# Problem 192: Falling Edge Detector

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a falling edge detector that monitors an input signal and produces a single-cycle high pulse on the output whenever the input transitions from 1 to 0.

## Module Interface

```verilog
module falling_edge_det(
    input clk, input rst, input signal_in, output edge_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `signal_in`: 1-bit input signal to monitor for falling edges

**Outputs:**
- `edge_out`: 1-bit output, high for one clock cycle on each falling edge of signal_in

**Behavior:**
- On `posedge clk`, if `rst` is high, both the internal state and `edge_out` reset to 0.
- Otherwise, store the previous value of `signal_in` in a register. Compute the falling edge detection as `~signal_in & prev_signal` and register it into `edge_out`.
- `edge_out` is a registered output. It goes high for one clock cycle when a falling edge of `signal_in` was detected (signal_in was 1 on the previous clock cycle and is 0 on the current cycle).
- `edge_out` is low in all other cases.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
