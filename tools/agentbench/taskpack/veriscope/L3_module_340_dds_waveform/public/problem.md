# Problem 340: Direct Digital Synthesis Waveform Generator

**Level**: 3 (Module Design)
**Category**: dsp

## Description

Design a Direct Digital Synthesis (DDS) waveform generator that produces sine (approximation), square, and sawtooth waveforms. The output frequency is controlled by a frequency tuning word.

## Module Interface

```verilog
module dds_waveform(
    input        clk,
    input        rst,
    input  [15:0] freq_word,
    input  [1:0]  wave_sel,
    output reg [7:0] wave_out
);
```

## Specification

- A 16-bit phase accumulator is incremented by `freq_word` on each clock cycle.
- The upper 8 bits of the phase accumulator (`phase_acc[15:8]`) represent the current phase (0-255 maps to 0 to 2*pi).
- The waveform is selected by `wave_sel`:
  - `2'b00`: **Sawtooth** - Output equals the upper 8 bits of the phase accumulator directly.
  - `2'b01`: **Square** - Output is 255 when the MSB of the phase accumulator is 1, and 0 when the MSB is 0.
  - `2'b10`: **Sine approximation** - Uses a quarter-wave lookup table (64 entries) with symmetry to generate a full sine wave approximation. The 64-entry table stores values for the first quadrant (0 to 90 degrees). The quadrant is determined by the top 2 bits of the 8-bit phase. See the lookup table below.
  - `2'b11`: **Triangle** - In the first half (MSB=0), output = phase*2 (ascending). In the second half (MSB=1), output = (255 - phase)*2 (descending), where phase is the lower 7 bits of the 8-bit phase value, scaled to cover the full 0-255 range.
- On reset (`rst` high), the phase accumulator and `wave_out` are cleared to 0.
- `wave_out` is registered (updated on the rising edge of `clk`).

## Sine Quarter-Wave Lookup Table (64 entries)

The 64-entry table for addresses 0 to 63 storing values for the first quadrant (0 to ~90 degrees):

```
Index:  0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15
Value: 128 131 134 137 140 143 146 149 152 155 158 162 165 167 170 173

Index: 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31
Value: 176 179 182 185 188 190 193 195 198 200 203 205 207 209 211 213

Index: 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47
Value: 215 217 219 221 222 224 225 227 228 229 231 232 233 234 234 235

Index: 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63
Value: 236 237 237 238 238 239 239 239 240 240 240 240 240 240 240 240
```

The quadrant mapping using the top 2 bits of the 8-bit phase (`phase[7:6]`):
- Quadrant 0 (`phase[7:6] == 2'b00`): table_addr = phase[5:0], wave_out = table[addr]
- Quadrant 1 (`phase[7:6] == 2'b01`): table_addr = ~phase[5:0] (63 - phase[5:0]), wave_out = table[addr]
- Quadrant 2 (`phase[7:6] == 2'b10`): table_addr = phase[5:0], wave_out = 255 - table[addr]
- Quadrant 3 (`phase[7:6] == 2'b11`): table_addr = ~phase[5:0], wave_out = 255 - table[addr]

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
