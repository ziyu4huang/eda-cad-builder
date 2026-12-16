# Problem 217: 8-bit Johnson Counter

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design an 8-bit Johnson counter (also known as a twisted ring counter or switch-tail counter). A Johnson counter shifts all bits right by one position each clock cycle, with the complement of the LSB fed back into the MSB. This produces a 16-state sequence (2N states for an N-bit counter).

## Module Interface

```verilog
module johnson_counter_8(
    input clk,
    input rst,
    output reg [7:0] q
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)

**Outputs:**
- `q[7:0]`: 8-bit Johnson counter output

**Behavior:**
- On `rst`: `q` resets to `8'b00000000`.
- On each rising edge of `clk` (when not in reset): `q <= {~q[0], q[7:1]}`.
- The counter produces a 16-state sequence:
  - `8'b00000000` -> `8'b10000000` -> `8'b11000000` -> `8'b11100000` ->
  - `8'b11110000` -> `8'b11111000` -> `8'b11111100` -> `8'b11111110` ->
  - `8'b11111111` -> `8'b01111111` -> `8'b00111111` -> `8'b00011111` ->
  - `8'b00001111` -> `8'b00000111` -> `8'b00000011` -> `8'b00000001` ->
  - Then repeats from `8'b00000000`.

## Notes

- This is a sequential circuit (uses clock and reset)
- Use non-blocking assignments (`<=`) in the always block
- The shift is rightward: MSB gets `~q[0]`, and bits 6:0 get `q[7:1]`
- The 16-state sequence has exactly one bit changing per transition
