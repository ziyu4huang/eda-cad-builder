# Problem 197: 8-bit Loadable Shift Register (Left)

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Description

Design an 8-bit shift register that supports parallel loading and left shifting with a serial input. The most significant bit is available as a serial output, allowing data to be shifted out MSB-first.

## Module Interface

```verilog
module shift_reg_left_8(
    input clk, input rst, input load, input shift_en,
    input serial_in, input [7:0] parallel_in,
    output serial_out, output [7:0] parallel_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `load`: 1-bit parallel load enable (active high)
- `shift_en`: 1-bit shift enable (active high)
- `serial_in`: 1-bit serial data input (enters at bit 0 during shift)
- `parallel_in[7:0]`: 8-bit parallel data input

**Outputs:**
- `serial_out`: 1-bit serial output (always reflects bit 7 of the register)
- `parallel_out[7:0]`: 8-bit parallel output (current register contents)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the register resets to `8'h00`.
  - Else if `load` is high, the register loads `parallel_in`.
  - Else if `shift_en` is high, the register shifts left: `reg = {reg[6:0], serial_in}`.
  - Otherwise, the register holds its current value.
- `serial_out` is always assigned to bit 7 of the register (combinational).
- Priority: rst > load > shift_en > hold.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Data is shifted out MSB-first through serial_out
- Follow standard synchronous design practices
