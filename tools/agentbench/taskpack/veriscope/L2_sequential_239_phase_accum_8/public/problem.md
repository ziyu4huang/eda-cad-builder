# Problem 239: Phase Accumulator (8-bit)

**Level**: 2 (Sequential Logic)
**Category**: arithmetic_sequential

## Description

Design an 8-bit phase accumulator, which is the core component of a Direct Digital Synthesizer (DDS) or Numerically Controlled Oscillator (NCO). On each clock cycle, the accumulator adds a programmable frequency word to the current phase value, wrapping naturally at 256.

## Module Interface

```verilog
module phase_accum_8(
    input clk, input rst, input [7:0] freq_word,
    output [7:0] phase
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `freq_word[7:0]`: 8-bit frequency control word added each cycle

**Outputs:**
- `phase[7:0]`: 8-bit accumulated phase value

**Behavior:**
- On `posedge clk`:
  - If `rst`: phase <= 8'd0
  - Else: phase <= phase + freq_word (natural 8-bit wrap-around)
- The output frequency is proportional to freq_word: f_out = f_clk * freq_word / 256
- With freq_word=1, phase increments by 1 each cycle (full cycle in 256 clocks)
- With freq_word=64, phase increments by 64 each cycle (full cycle in 4 clocks)
- With freq_word=128, phase increments by 128 each cycle (full cycle in 2 clocks)
- The freq_word can change dynamically at any time.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Overflow wraps naturally (8-bit addition discards carry)
- This is the simplest form of a DDS - in practice, the phase output would index a lookup table (e.g., sine ROM)
- Follow standard synchronous design practices
