# Problem 196: Sequence Generator (1-2-4-8-4-2 repeat)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a sequence generator that outputs a bouncing pattern of values: 1, 2, 4, 8, 4, 2, and then repeats. This creates a "ping-pong" or "bounce" pattern where a single bit appears to shift left and then right through a 4-bit field.

## Module Interface

```verilog
module seq_generator(
    input clk, input rst, output [3:0] value
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)

**Outputs:**
- `value[3:0]`: 4-bit output value

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `value` resets to `4'd1` and the internal state counter resets to 0.
  - Otherwise, the output cycles through the following 6-state sequence:
    - State 0: value = 1  (4'b0001)
    - State 1: value = 2  (4'b0010)
    - State 2: value = 4  (4'b0100)
    - State 3: value = 8  (4'b1000)
    - State 4: value = 4  (4'b0100)
    - State 5: value = 2  (4'b0010)
  - After state 5, the sequence wraps back to state 0.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The sequence has a period of 6 clock cycles
- Can be implemented using a counter with a case statement or a lookup table
- Follow standard synchronous design practices
