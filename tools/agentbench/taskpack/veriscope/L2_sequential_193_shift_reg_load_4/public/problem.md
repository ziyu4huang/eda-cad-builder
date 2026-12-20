# Problem 193: 4-bit Shift Register with Parallel Load

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Description

Design a 4-bit shift register that supports parallel loading and right-shifting with a serial input. When load is active, the register loads the parallel input data. When shift_en is active (and load is not), the register shifts right with the serial input entering the MSB. The LSB is output as serial_out, and the full register contents are available as parallel_out.

## Module Interface

```verilog
module shift_reg_load_4(
    input clk, input rst, input load, input shift_en, input serial_in,
    input [3:0] parallel_in, output serial_out, output [3:0] parallel_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `load`: 1-bit parallel load enable (active high)
- `shift_en`: 1-bit shift enable (active high)
- `serial_in`: 1-bit serial data input (enters MSB on shift)
- `parallel_in[3:0]`: 4-bit parallel data input

**Outputs:**
- `serial_out`: 1-bit serial data output (LSB of register)
- `parallel_out[3:0]`: 4-bit parallel data output (current register contents)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the register resets to 4'b0000.
  - Else if `load` is high, the register loads `parallel_in`.
  - Else if `shift_en` is high, the register shifts right: `reg = {serial_in, reg[3:1]}`.
  - Otherwise, the register holds its value.
- `serial_out` is always `reg[0]` (the LSB).
- `parallel_out` is always the full register value.
- Priority: rst > load > shift_en > hold.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
