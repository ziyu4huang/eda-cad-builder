# Problem 241: 8-bit History Shift Register with Search

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Description

Design an 8-entry history buffer that stores the most recent 8 values pushed into it. The buffer supports a combinational search that reports whether a given value exists in the buffer and its position (0 = most recent entry).

## Module Interface

```verilog
module history_search(
    input clk, input rst, input [7:0] data_in, input push,
    input [7:0] search_val,
    output found, output [2:0] position
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit data to push into the buffer
- `push`: 1-bit signal to push data_in into position 0
- `search_val[7:0]`: 8-bit value to search for in the buffer

**Outputs:**
- `found`: 1-bit output, high if search_val matches any entry in the buffer
- `position[2:0]`: 3-bit index of the first (nearest/newest) matching entry (0 = newest, 7 = oldest); valid only when found=1

**Behavior:**
- The buffer consists of 8 entries: buf[0] (newest) through buf[7] (oldest).
- On `posedge clk`:
  - If `rst`: all 8 entries are cleared to 0.
  - Else if `push`: shift all entries by one position (buf[7] is discarded, buf[6]->buf[7], ..., buf[0]->buf[1]) and store data_in into buf[0].
- Search is combinational (not clocked):
  - Compare search_val against all 8 entries simultaneously.
  - If any match, found=1 and position is the index of the first match starting from 0 (priority: 0 has highest priority).
  - If no match, found=0 and position is don't-care (output 0).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The search logic is purely combinational (assign or always @(*))
- Position 0 is the most recently pushed value
- After reset, all entries are 0, so searching for 0 will find a match at position 0
- Follow standard synchronous design practices
