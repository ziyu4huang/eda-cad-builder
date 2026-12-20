# Problem 199: Debounce Filter (4-cycle)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a digital debounce filter that requires the input signal to be stable for 4 consecutive clock cycles before the output changes to match the input. This filters out short glitches and bouncing on the input signal.

## Module Interface

```verilog
module debounce_4cycle(
    input clk, input rst, input noisy_in, output clean_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `noisy_in`: 1-bit noisy input signal

**Outputs:**
- `clean_out`: 1-bit debounced output signal

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the output resets to 0 and the internal counter resets to 0.
  - Otherwise:
    - If `noisy_in` differs from `clean_out`, a stability counter increments.
    - If `noisy_in` changes (differs from its previous sampled value), the counter resets to 0.
    - When the counter reaches 3 (meaning 4 consecutive cycles of stable input differing from output, counting 0,1,2,3), `clean_out` updates to match `noisy_in` and the counter resets.
    - If `noisy_in` equals `clean_out`, the counter resets to 0 (input matches output, no change needed).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The filter requires 4 consecutive stable cycles; any glitch resets the counter
- Follow standard synchronous design practices
