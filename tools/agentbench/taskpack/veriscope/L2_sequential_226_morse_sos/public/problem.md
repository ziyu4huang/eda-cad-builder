# Problem 226: Morse Code Generator (SOS)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a Morse code generator that outputs the SOS distress signal. When the `start` input is pulsed, the module outputs the complete SOS pattern on `morse_out` with proper Morse timing, and asserts `busy` during the entire transmission.

## Module Interface

```verilog
module morse_sos(
    input clk, input rst, input start, output morse_out, output busy
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `start`: 1-bit input, pulse to begin SOS transmission

**Outputs:**
- `morse_out`: 1-bit Morse code output signal
- `busy`: 1-bit output, high during transmission

**Morse Timing:**
- Dot: `morse_out` = 1 for 1 clock cycle
- Dash: `morse_out` = 1 for 3 clock cycles
- Gap between elements (within a letter): `morse_out` = 0 for 1 clock cycle
- Gap between letters: `morse_out` = 0 for 3 clock cycles

**SOS Pattern:**
- S: dot, gap, dot, gap, dot (5 cycles)
- Letter gap (3 cycles)
- O: dash, gap, dash, gap, dash (11 cycles)
- Letter gap (3 cycles)
- S: dot, gap, dot, gap, dot (5 cycles)
- Total: 27 clock cycles

**Behavior:**
- When idle (busy=0), if `start` is asserted, begin SOS transmission on the next clock edge.
- During transmission (busy=1), ignore new `start` signals.
- After the complete SOS pattern, return to idle (busy=0, morse_out=0).
- On `rst`, abort any transmission and return to idle.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- A counter-based FSM or a fixed pattern sequence are both valid approaches
- Follow standard synchronous design practices
