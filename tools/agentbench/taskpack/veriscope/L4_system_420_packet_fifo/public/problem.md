# Problem 420: Packet FIFO with Commit/Rollback

**Level**: 4 (System Design)
**Category**: memory

## Description

Design a 16-deep, 8-bit wide packet-mode FIFO. Data written into the FIFO is only made visible to the reader after a commit operation. A rollback operation discards all uncommitted writes.

## Module Interface

```verilog
module packet_fifo_16x8(
    input clk,
    input rst,
    input wr_en,
    input [7:0] wr_data,
    input commit,
    input rollback,
    input rd_en,
    output reg [7:0] rd_data,
    output empty,
    output full,
    output pkt_available
);
```

## Specification

- **FIFO depth**: 16 entries, 8 bits each.
- **Write pointer**: Maintained internally. The write pointer advances on each `wr_en`. Writes go to a tentative area.
- **Commit pointer**: A separate pointer tracks the boundary of committed data. On `commit`, the commit pointer is advanced to match the current write pointer, making all tentative data visible to the reader.
- **Rollback**: On `rollback`, the write pointer is reset to the commit pointer, discarding all uncommitted writes.
- **Read pointer**: Advances on `rd_en`. Reading is only allowed from committed data.
- **empty**: High when there is no committed data available for reading (read pointer == commit pointer).
- **full**: High when the FIFO has no space for new writes (write pointer would wrap around to the read pointer). Based on write pointer vs read pointer, not commit pointer.
- **pkt_available**: High when there is committed data available for reading (commit pointer != read pointer).
- **rd_data**: The data at the current read pointer. Updated synchronously on `rd_en`.
- **Reset**: Synchronous active-high. Clears all pointers to 0 and `rd_data` to 0.
- **Priority**: If `commit` and `rollback` are both asserted simultaneously, `rollback` takes priority.
- **commit and wr_en**: Can be asserted in the same cycle. The write for that cycle is included in the commit.

## Timing

- All operations are synchronous to the rising edge of `clk`.
