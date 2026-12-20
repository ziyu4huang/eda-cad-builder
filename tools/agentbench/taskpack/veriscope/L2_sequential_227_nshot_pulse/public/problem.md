# Problem 227: N-Shot Pulse Generator (N=4)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design an N-shot pulse generator with N=4. On a rising edge of the trigger input, the module outputs exactly 4 consecutive clock cycles where `pulse_out` is high. The `active` signal indicates the module is currently generating pulses and new triggers should be ignored.

## Module Interface

```verilog
module nshot_pulse(
    input clk, input rst, input trigger, output pulse_out, output active
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `trigger`: 1-bit trigger input

**Outputs:**
- `pulse_out`: 1-bit pulse output, high for exactly 4 clock cycles
- `active`: 1-bit output, high during the 4-cycle pulse generation

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `pulse_out` = 0, `active` = 0, counter resets.
  - When idle (active=0) and a rising edge of `trigger` is detected (trigger goes from 0 to 1), begin the 4-cycle pulse.
  - During the 4-cycle pulse, `pulse_out` = 1 and `active` = 1.
  - After 4 cycles, return to idle: `pulse_out` = 0, `active` = 0.
  - While active, any new trigger edges are ignored.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The trigger is edge-sensitive (rising edge), not level-sensitive
- Follow standard synchronous design practices
