# Problem 249: Serial Parity Generator

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a serial parity generator that computes the running XOR (even) parity of serial data bits within a frame. The `frame_start` signal resets the parity accumulator to begin a new frame. Each valid data bit is XORed into the accumulator. The `parity_valid` output indicates that at least one data bit has been received since the last frame start.

## Module Interface

```verilog
module serial_parity_gen(
    input clk, input rst,
    input data_in, input data_valid, input frame_start,
    output parity_out, output parity_valid
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in`: 1-bit serial data input
- `data_valid`: 1-bit signal indicating data_in is valid
- `frame_start`: 1-bit signal to start a new frame (resets parity accumulator)

**Outputs:**
- `parity_out`: 1-bit current accumulated XOR parity
- `parity_valid`: 1-bit flag, high when at least one valid bit has been received since frame_start/reset

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: parity_out <= 0, parity_valid <= 0
  - Else if `frame_start` is high: parity_out <= 0, parity_valid <= 0 (start new frame)
  - Else if `data_valid` is high:
    - parity_out <= parity_out ^ data_in
    - parity_valid <= 1
- `frame_start` has priority over `data_valid`
- Even parity: parity_out is 0 when an even number of 1-bits received, 1 when odd

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- XOR parity: parity_out accumulates XOR of all valid data_in bits
- Follow standard synchronous design practices
