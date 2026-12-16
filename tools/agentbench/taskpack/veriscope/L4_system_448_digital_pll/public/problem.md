# Problem 448: Digital Phase-Locked Loop

**Level**: 4 (System Design)
**Category**: clock

## Description

Design a digital PLL (DPLL) that locks its output clock to a reference clock. The DPLL consists of a phase detector, a digital loop filter, and a digitally-controlled oscillator (DCO). The system operates using a high-frequency system clock for internal processing.

## Module Interface

```verilog
module dpll(
    input clk_ref,
    input rst,
    output reg clk_out,
    output reg lock_detect,
    output reg [7:0] freq_word
);
```

## Specification

### Architecture
The DPLL uses a simple bang-bang approach operating on the reference clock edges:

1. **Phase Detector**: Compares the `clk_ref` rising edges with `clk_out` rising edges. Outputs UP if `clk_out` is slow (clk_out edge is late relative to clk_ref), DOWN if `clk_out` is fast.

2. **Loop Filter**: A simple integrator. Maintains an 8-bit frequency control word (`freq_word`). On each `clk_ref` rising edge:
   - If UP: `freq_word` increments by 1 (saturates at 255)
   - If DOWN: `freq_word` decrements by 1 (saturates at 0)
   - Initial value after reset: 128 (midpoint)

3. **DCO (Digitally-Controlled Oscillator)**: Generates `clk_out` by toggling a divider counter. A phase accumulator counts up by `freq_word` each reference clock cycle. `clk_out` is derived from the MSB of the accumulator (bit 7 of an internal 8-bit accumulator). Higher `freq_word` values produce a higher output frequency relative to the reference.

### Lock Detection
- `lock_detect` is asserted when the phase error has been small (same UP/DOWN direction not asserted for more than 2 consecutive reference cycles). Specifically, if the phase detector output alternates between UP and DOWN for 4 consecutive reference edges, lock is declared.
- `lock_detect` is deasserted if the same direction persists for 4 consecutive edges.

### Detailed Operation
- The module uses `clk_ref` as its operating clock.
- An internal 8-bit phase accumulator is incremented by `freq_word` each `clk_ref` rising edge.
- `clk_out` = MSB of the phase accumulator (bit 7).
- The phase detector compares the current `clk_out` transition with the `clk_ref` edge: if `clk_out` was 0 at the `clk_ref` rising edge, the DCO is slow (UP); if `clk_out` was 1, the DCO may be fast (DOWN).

### Reset Behavior
- On `rst` (synchronous, active-high, sampled on `clk_ref`), `freq_word` is set to 128, the phase accumulator is cleared, `clk_out` is 0, `lock_detect` is 0.

## Timing

- All operations are synchronous to the rising edge of `clk_ref`.
