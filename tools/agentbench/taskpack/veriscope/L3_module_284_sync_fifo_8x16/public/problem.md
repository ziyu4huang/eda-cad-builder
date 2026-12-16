# Problem 284: Synchronous FIFO (8-deep, 16-bit)

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design a synchronous FIFO (First-In, First-Out) buffer with 8 entries, each 16 bits wide. The FIFO provides full/empty status flags and an occupancy count.

## Module Interface

```verilog
module sync_fifo_8x16(
    input         clk,
    input         rst,
    input         wr_en,
    input         rd_en,
    input  [15:0] din,
    output [15:0] dout,
    output        full,
    output        empty,
    output [3:0]  count
);
```

## Specification

- **Depth**: 8 entries, each 16 bits wide.
- **Write**: On rising edge of `clk`, if `wr_en` is asserted and FIFO is not full, store `din` into the FIFO and advance the write pointer.
- **Read**: On rising edge of `clk`, if `rd_en` is asserted and FIFO is not empty, output the oldest entry on `dout` and advance the read pointer.
- **Simultaneous Read/Write**: When both `wr_en` and `rd_en` are asserted and FIFO is neither full nor empty, both operations occur and the count remains unchanged.
- **Flags**:
  - `full`: Asserted when the FIFO contains 8 entries. Writes are ignored when full.
  - `empty`: Asserted when the FIFO contains 0 entries. Reads are ignored when empty.
  - `count`: 4-bit value representing the current number of entries in the FIFO (0 to 8).
- **Reset**: Synchronous active-high reset. Clears all pointers and count. `dout` becomes 0 after reset.
