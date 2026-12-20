# Problem 191: Pulse Generator (Rising Edge to Pulse)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a pulse generator that detects the rising edge of an input signal and produces a single-cycle high pulse on the output. The output should be high for exactly one clock cycle each time the input transitions from 0 to 1.

## Module Interface

```verilog
module pulse_generator(
    input clk, input rst, input signal_in, output pulse_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `signal_in`: 1-bit input signal to monitor for rising edges

**Outputs:**
- `pulse_out`: 1-bit output, high for one clock cycle on each rising edge of signal_in

**Behavior:**
- On `posedge clk`, if `rst` is high, both the internal state and `pulse_out` reset to 0.
- Otherwise, store the previous value of `signal_in` in a register. Compute the rising edge detection as `signal_in & ~prev_signal` and register it into `pulse_out`.
- `pulse_out` is a registered output. It goes high for one clock cycle when a rising edge of `signal_in` was detected (signal_in was 0 on the previous clock cycle and is 1 on the current cycle).
- `pulse_out` is low in all other cases (signal_in stays high, stays low, or falls from 1 to 0).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
