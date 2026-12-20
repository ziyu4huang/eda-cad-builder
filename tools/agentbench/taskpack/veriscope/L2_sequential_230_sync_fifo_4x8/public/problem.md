# Problem 230: Synchronous FIFO (4-deep, 8-bit)

**Level**: 2 (Sequential Logic)
**Category**: memory

## Description

Design a synchronous FIFO (First-In First-Out) buffer with 4 entries, each 8 bits wide. The FIFO supports simultaneous read and write operations, and provides full, empty, and count status signals.

## Module Interface

```verilog
module sync_fifo_4x8(
    input clk, input rst, input wr_en, input rd_en,
    input [7:0] data_in,
    output [7:0] data_out, output full, output empty, output [2:0] count
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `wr_en`: 1-bit write enable
- `rd_en`: 1-bit read enable
- `data_in[7:0]`: 8-bit data to write

**Outputs:**
- `data_out[7:0]`: 8-bit data read from FIFO head
- `full`: 1-bit flag, high when FIFO contains 4 entries
- `empty`: 1-bit flag, high when FIFO contains 0 entries
- `count[2:0]`: 3-bit count of current number of entries (0 to 4)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: clear all entries, reset read/write pointers, count = 0.
  - If `wr_en` is high and FIFO is not full: write data_in to the tail, increment write pointer and count.
  - If `rd_en` is high and FIFO is not empty: increment read pointer, decrement count.
  - If both `wr_en` and `rd_en` are high and FIFO is neither full nor empty: write and read simultaneously, count stays the same.
  - Writes to a full FIFO are ignored. Reads from an empty FIFO are ignored.
- `data_out` continuously reflects the data at the read pointer (head of FIFO).
- `full` = (count == 4), `empty` = (count == 0).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Use a circular buffer with read and write pointers
- Follow standard synchronous design practices
