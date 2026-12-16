# Problem 428: DMA with Scatter-Gather Descriptors

**Level**: 4 (System Design)
**Category**: system

## Description

Design a DMA engine with scatter-gather descriptor support. The DMA reads a linked list of descriptors from memory, and for each descriptor, transfers a block of data from source to destination. Each descriptor contains source address, destination address, transfer length, and a pointer to the next descriptor.

## Module Interface

```verilog
module dma_sg(
    input clk,
    input rst,
    input start,
    input [7:0] desc_addr,
    output reg done,
    output reg busy,
    output reg [7:0] mem_addr,
    input [7:0] mem_rdata,
    output reg [7:0] mem_wdata,
    output reg mem_we,
    output reg mem_re,
    input mem_ready
);
```

## Specification

### Descriptor Format (4 bytes in memory, stored at consecutive addresses)

| Offset | Field     | Description                                  |
|--------|-----------|----------------------------------------------|
| +0     | src_addr  | Source address (8 bits)                      |
| +1     | dst_addr  | Destination address (8 bits)                 |
| +2     | length    | Number of bytes to transfer (8 bits, 1-255)  |
| +3     | next_ptr  | Address of next descriptor (0 = end of list) |

### Operation

1. When `start` is pulsed high for one cycle, the DMA begins by reading the descriptor at the address provided in `desc_addr`.
2. **Fetch Descriptor**: The DMA reads 4 consecutive bytes from memory starting at the descriptor address (src_addr, dst_addr, length, next_ptr). For each byte read, it asserts `mem_re` and waits for `mem_ready` to be high.
3. **Transfer Data**: The DMA copies `length` bytes from source to destination:
   - For each byte: read from `src_addr + offset` (assert `mem_re`, wait for `mem_ready`), then write to `dst_addr + offset` (assert `mem_we`, wait for `mem_ready`).
   - Increment the offset after each byte transfer.
4. **Next Descriptor**: After completing the transfer, if `next_ptr` is non-zero, the DMA fetches the next descriptor at `next_ptr` and repeats. If `next_ptr` is zero, the DMA is done.
5. `busy` is high while the DMA is operating.
6. `done` pulses high for one cycle when all transfers in the descriptor chain are complete.

### Memory Interface

- To read: assert `mem_re` with `mem_addr` set. Data is valid on `mem_rdata` when `mem_ready` is high. Deassert `mem_re` after the read completes.
- To write: assert `mem_we` with `mem_addr` and `mem_wdata` set. Write completes when `mem_ready` is high. Deassert `mem_we` after the write completes.
- `mem_ready` may be asserted in the same cycle as the request or in a later cycle.

### Reset

- On synchronous active-high reset, all outputs are deasserted and the DMA is idle.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
