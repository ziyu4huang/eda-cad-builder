# Problem 294: Debouncer with Configurable Delay

**Level**: 3 (Module Design)
**Category**: peripheral

## Description

Design a debouncer that filters out glitches from a noisy input signal. The output should only change after the input has been stable for a configurable number of clock cycles.

## Module Interface

```verilog
module debouncer_config(
    input clk,
    input rst,
    input noisy_in,
    input [7:0] delay_val,
    output reg clean_out
);
```

## Specification

- On reset (`rst` high), `clean_out` is set to 0 and the internal counter is cleared.
- An internal counter tracks how many consecutive clock cycles `noisy_in` has been different from `clean_out`.
- When `noisy_in` differs from `clean_out`, the counter increments each clock cycle.
- When the counter reaches `delay_val`, `clean_out` updates to match `noisy_in` and the counter resets.
- If `noisy_in` changes (glitches back) before the counter reaches `delay_val`, the counter resets to 0.
- If `delay_val` is 0, the output should follow the input with one clock cycle delay (counter immediately reaches the threshold).

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
