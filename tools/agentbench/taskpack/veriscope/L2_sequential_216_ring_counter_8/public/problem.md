# Problem 216: 8-bit Ring Counter

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design an 8-bit ring counter. A ring counter circulates a single '1' bit through all 8 positions in a walking-one pattern. On reset, the counter initializes to `8'b00000001` (only bit 0 is set). Each clock cycle, the pattern shifts left by one position, with the MSB wrapping around to the LSB.

## Module Interface

```verilog
module ring_counter_8(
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
- `q[7:0]`: 8-bit ring counter output

**Behavior:**
- On `rst`: `q` resets to `8'b00000001`.
- On each rising edge of `clk` (when not in reset): the bits rotate left: `q <= {q[6:0], q[7]}`.
- The counter produces the following 8-state sequence:
  - `8'b00000001`
  - `8'b00000010`
  - `8'b00000100`
  - `8'b00001000`
  - `8'b00010000`
  - `8'b00100000`
  - `8'b01000000`
  - `8'b10000000`
  - Then repeats from `8'b00000001`.

## Notes

- This is a sequential circuit (uses clock and reset)
- Use non-blocking assignments (`<=`) in the always block
- The rotation is a left shift with MSB wrapping to LSB
