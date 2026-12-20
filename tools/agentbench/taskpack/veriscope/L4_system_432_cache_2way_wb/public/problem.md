# Problem 432: 2-Way Set-Associative Write-Back Cache

**Level**: 4 (System Design)
**Category**: system

## Description

Design a 2-way set-associative write-back cache with 4 sets and 4 bytes per cache line. The cache uses LRU (Least Recently Used) replacement and a write-back policy with dirty bits.

## Module Interface

```verilog
module cache_2way_wb(
    input clk,
    input rst,
    input [15:0] cpu_addr,
    input [7:0] cpu_din,
    input cpu_we,
    input cpu_re,
    output reg [7:0] cpu_dout,
    output reg cpu_ready,
    output reg [15:0] mem_addr,
    input [7:0] mem_din,
    output reg [7:0] mem_dout,
    output reg mem_we,
    output reg mem_re,
    input mem_ready
);
```

## Specification

### Cache Organization
- **2 ways** (way 0 and way 1)
- **4 sets** (indexed by address bits [3:2])
- **4 bytes per line** (offset selected by address bits [1:0])
- **Tag**: address bits [15:4]
- **Set index**: address bits [3:2]
- **Byte offset**: address bits [1:0]

### Per-Line Metadata
Each cache line (per way, per set) has:
- `valid`: 1 bit, indicates if the line contains valid data
- `dirty`: 1 bit, indicates if the line has been modified (write-back needed)
- `tag`: 12 bits, the tag portion of the address
- `data`: 4 bytes (32 bits total)

### LRU Tracking
- Each set has a 1-bit LRU indicator: 0 means way 0 was least recently used, 1 means way 1.
- On any hit (read or write) to a way, the LRU bit is updated to point to the OTHER way.
- On a miss, the LRU way is selected for replacement.

### Read Operation (cpu_re = 1)
1. Check both ways in the addressed set for a tag match with valid=1.
2. **Hit**: Return the data byte at the requested offset. Assert `cpu_ready` for one cycle. Update LRU.
3. **Miss**:
   a. Select the victim way using LRU.
   b. If the victim is valid and dirty, write back all 4 bytes to main memory (4 sequential writes with `mem_we`).
   c. Fetch the new line from main memory (4 sequential reads with `mem_re`).
   d. Store the fetched line in the victim way, set valid=1, dirty=0, update tag.
   e. Return the requested byte. Assert `cpu_ready`. Update LRU.

### Write Operation (cpu_we = 1)
1. Check both ways for a tag match with valid=1.
2. **Hit**: Write the data byte to the cache line at the requested offset. Set dirty=1. Assert `cpu_ready`. Update LRU.
3. **Miss** (write-allocate):
   a. Select the victim way using LRU.
   b. If the victim is valid and dirty, write back all 4 bytes to main memory.
   c. Fetch the new line from main memory (4 reads).
   d. Store the fetched line, then overwrite the addressed byte with `cpu_din`. Set valid=1, dirty=1, update tag.
   e. Assert `cpu_ready`. Update LRU.

### Memory Interface
- Read: assert `mem_re` with `mem_addr`. Data valid on `mem_din` when `mem_ready` is high.
- Write: assert `mem_we` with `mem_addr` and `mem_dout`. Complete when `mem_ready` is high.
- `mem_ready` is asserted combinationally in the same cycle as the request.

### Reset
- On synchronous active-high reset, all valid bits are cleared, all dirty bits are cleared, LRU bits are 0, and all outputs are deasserted.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
