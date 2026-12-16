# Problem 328: Numerically Controlled Oscillator (NCO)

**Level**: 3 (Module Design)
**Category**: dsp

## Description

Design a 16-bit Numerically Controlled Oscillator (NCO) with a phase accumulator and a sine wave lookup table.

## Module Interface

```verilog
module nco_16bit(
    input clk,
    input rst,
    input [15:0] freq_word,
    output reg [15:0] phase_out,
    output reg [7:0] sine_out
);
```

## Specification

### Phase Accumulator
- A 16-bit phase accumulator that adds `freq_word` on each clock cycle.
- `phase_out` reflects the current value of the phase accumulator.
- The accumulator wraps naturally at 16 bits (modulo 2^16).
- On reset, the phase accumulator is cleared to 0.

### Sine Lookup Table
- The top 6 bits of the phase accumulator (`phase_out[15:10]`) index into a 64-entry sine lookup table.
- Each entry is 8 bits, representing unsigned values from 0 to 255.
- The sine wave maps one full period (0 to 2*pi) across the 64 entries.
- The lookup table values are:
  - For index i (0 to 63): value = round(127.5 + 127.5 * sin(2*pi*i/64))
  - This produces values ranging from 0 (at the negative peak) to 255 (at the positive peak), with 128 at the zero crossings.

### Specific Table Values (index: value)
```
 0:128,  1:140,  2:152,  3:165,  4:176,  5:188,  6:198,  7:208,
 8:218,  9:226, 10:234, 11:240, 12:245, 13:250, 14:253, 15:254,
16:255, 17:254, 18:253, 19:250, 20:245, 21:240, 22:234, 23:226,
24:218, 25:208, 26:198, 27:188, 28:176, 29:165, 30:152, 31:140,
32:128, 33:115, 34:103, 35: 90, 36: 79, 37: 67, 38: 57, 39: 47,
40: 37, 41: 29, 42: 21, 43: 15, 44: 10, 45:  5, 46:  2, 47:  1,
48:  0, 49:  1, 50:  2, 51:  5, 52: 10, 53: 15, 54: 21, 55: 29,
56: 37, 57: 47, 58: 57, 59: 67, 60: 79, 61: 90, 62:103, 63:115
```

### Pipeline
- The sine lookup is registered: on each clock cycle, the phase accumulator is updated, and the sine value corresponding to the NEW phase is output on the SAME clock edge (single-cycle latency from freq_word change to phase_out and sine_out update).
- Both `phase_out` and `sine_out` are registered outputs updated on the same clock edge.

### Reset
- Synchronous active-high reset.
- On reset: `phase_out` = 0, `sine_out` = 128 (value at phase 0).

## Timing

- All operations are synchronous to the rising edge of `clk`.
