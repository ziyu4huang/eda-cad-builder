# Problem 317: Asynchronous FIFO with Gray Code Pointers

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design an asynchronous FIFO (First-In, First-Out) buffer that operates between two independent clock domains. The FIFO uses Gray code pointers for safe clock domain crossing.

## Module Interface

```verilog
module async_fifo_gray_8x8(
    input        wr_clk,
    input        rd_clk,
    input        rst,
    input        wr_en,
    input        rd_en,
    input  [7:0] wr_data,
    output [7:0] rd_data,
    output       full,
    output       empty
);
```

## Specification

- The FIFO has 8 entries, each 8 bits wide (depth = 8).
- **Write side** (wr_clk domain):
  - When `wr_en` is high and `full` is low, write `wr_data` into the FIFO on the rising edge of `wr_clk`.
  - `full` indicates the FIFO is full and cannot accept more data.
- **Read side** (rd_clk domain):
  - When `rd_en` is high and `empty` is low, advance the read pointer on the rising edge of `rd_clk`.
  - `rd_data` outputs the data at the current read pointer (read-ahead / first-word-fall-through style, or standard read where data appears after rd_en).
  - `empty` indicates the FIFO has no data to read.
- **Gray code synchronization**:
  - Write and read pointers are converted to Gray code before crossing clock domains.
  - Gray code pointers are synchronized using two-stage flip-flop synchronizers.
  - The pointers are (DEPTH_BITS+1) bits wide (4 bits for depth=8) to distinguish full from empty.
- **Reset** (`rst`): Asynchronous active-high reset that clears both write and read pointers and sets `empty` high and `full` low.
- `full` is computed in the write clock domain by comparing the write Gray pointer with the synchronized read Gray pointer.
- `empty` is computed in the read clock domain by comparing the read Gray pointer with the synchronized write Gray pointer.

## Timing

- Write operations are synchronous to `wr_clk`.
- Read operations are synchronous to `rd_clk`.
- `rst` is asynchronous active-high reset.
