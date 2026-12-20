# Problem 389: Simple DMA Engine

**Level**: 4 (System Design)
**Category**: system

## Description

Design a simple DMA (Direct Memory Access) engine that copies a block of data from a source address to a destination address in memory. The engine reads one byte at a time from the source, then writes it to the destination, repeating for the specified length.

## Module Interface

```verilog
module dma_engine(
    input clk,
    input rst,
    input start,
    input [15:0] src_addr,
    input [15:0] dst_addr,
    input [7:0] length,
    output reg done,
    output reg busy,
    output reg [15:0] mem_addr,
    input [7:0] mem_data_in,
    output reg [7:0] mem_data_out,
    output reg mem_we,
    output reg mem_re,
    input mem_ready
);
```

## Specification

### Operation
1. When `start` is pulsed high for one cycle while `busy` is low, the DMA engine latches `src_addr`, `dst_addr`, and `length`, then begins the transfer.
2. For each byte, the engine:
   - Issues a read request (`mem_re` = 1) with `mem_addr` = current source address
   - Waits for `mem_ready` to go high, latches `mem_data_in`
   - Issues a write request (`mem_we` = 1) with `mem_addr` = current destination address, `mem_data_out` = latched data
   - Waits for `mem_ready` to go high
   - Increments source and destination address counters, decrements byte counter
3. When all bytes are transferred, asserts `done` for one cycle and deasserts `busy`.

### FSM States
- **IDLE**: Waiting for `start`. `busy` = 0, `done` = 0.
- **READ**: Issuing read request, waiting for `mem_ready`.
- **WRITE**: Issuing write request, waiting for `mem_ready`.
- **DONE**: Assert `done` for one cycle, return to IDLE.

### Edge Cases
- If `length` = 0, assert `done` immediately without any transfers.
- `start` is ignored while `busy` is asserted.

### Reset
- On `rst` high: IDLE state, all outputs deasserted.

### Timing
- All operations synchronous to rising edge of `clk`.
- `rst` is synchronous active-high.
