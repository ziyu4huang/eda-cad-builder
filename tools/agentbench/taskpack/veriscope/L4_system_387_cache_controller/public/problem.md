# Problem 387: Direct-Mapped Write-Back Cache Controller

**Level**: 4 (System Design)
**Category**: system

## Description

Design a direct-mapped write-back cache controller with 4 cache lines, 4 words (bytes) per line, 16-bit address, and 8-bit data. The controller interfaces between a CPU and main memory.

## Module Interface

```verilog
module cache_ctrl_dm(
    input clk,
    input rst,
    input [15:0] cpu_addr,
    input [7:0] cpu_data_in,
    input cpu_we,
    input cpu_re,
    output reg [7:0] cpu_data_out,
    output reg cpu_ready,
    output reg [15:0] mem_addr,
    input [7:0] mem_data_in,
    output reg [7:0] mem_data_out,
    output reg mem_we,
    output reg mem_re,
    input mem_ready
);
```

## Specification

### Address Breakdown (16-bit address)
- Bits [1:0]: Word offset (2 bits, selects 1 of 4 bytes in a line)
- Bits [3:2]: Line index (2 bits, selects 1 of 4 cache lines)
- Bits [15:4]: Tag (12 bits)

### Cache Structure
- 4 cache lines, each containing:
  - Valid bit (1 bit)
  - Dirty bit (1 bit)
  - Tag (12 bits)
  - Data (4 bytes = 32 bits)

### FSM States
1. **IDLE**: Waiting for CPU request. No memory operations active.
2. **COMPARE**: Compare tag on CPU read/write request. On hit, serve immediately. On miss, transition to WRITE_BACK if dirty, or ALLOCATE if clean.
3. **WRITE_BACK**: Write dirty cache line back to memory, one word at a time (4 cycles with mem_ready). After all 4 words written, transition to ALLOCATE.
4. **ALLOCATE**: Read new cache line from memory, one word at a time (4 cycles with mem_ready). After all 4 words read, update tag, set valid, clear dirty, transition to COMPARE to re-check.

### Behavior
- **Read Hit**: Return data from cache in one cycle, assert `cpu_ready`.
- **Write Hit**: Write data to cache, set dirty bit, assert `cpu_ready`.
- **Read/Write Miss (clean)**: Go to ALLOCATE, fetch line, then serve request.
- **Read/Write Miss (dirty)**: Go to WRITE_BACK, evict line, then ALLOCATE, then serve.
- `cpu_ready` is asserted for exactly one cycle when the CPU request is served.
- Memory transfers require `mem_ready` to be high to complete each word transfer.

### Reset
- All valid bits cleared, all dirty bits cleared.
- FSM starts in IDLE state.
- All outputs deasserted.
