# Problem 246: 8-bit Barrel Shift Register

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Description

Design an 8-bit register that supports loading a value and performing logical left shifts by a variable amount (0 to 7 bits) in a single clock cycle. The shift fills vacated positions with zeros.

## Module Interface

```verilog
module barrel_shift_reg(
    input clk, input rst,
    input [7:0] data_in, input load,
    input [2:0] shift_amount, input shift_en,
    output [7:0] data_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit parallel data input
- `load`: 1-bit load enable (load data_in into register)
- `shift_amount[2:0]`: 3-bit shift amount (0-7)
- `shift_en`: 1-bit shift enable

**Outputs:**
- `data_out[7:0]`: 8-bit current register value

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: data_out <= 0
  - Else if `load` is high: data_out <= data_in
  - Else if `shift_en` is high: data_out <= data_out << shift_amount (logical left shift, zero-fill)
- `load` has priority over `shift_en`
- Shift amount of 0 with shift_en results in no change

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Logical left shift: vacated LSBs filled with 0
- Follow standard synchronous design practices
