# Problem 413: 4-Way Set-Associative Tag Memory with LRU

**Level**: 4 (System Design)
**Category**: system

## Description

Design a 4-way set-associative tag memory with LRU (Least Recently Used) replacement policy. The cache has 8 sets, each containing 4 ways.

## Module Interface

```verilog
module tag_mem_4way(
    input clk,
    input rst,
    input [11:0] addr,       // {tag[7:0], set[2:0], offset[0]}
    input lookup,
    input write,
    input [7:0] write_data,
    output reg hit,
    output reg [7:0] hit_data,
    output reg evict,
    output reg [7:0] evict_data
);
```

## Specification

### Address Format
- `addr[11:4]` = tag (8 bits)
- `addr[3:1]` = set index (3 bits, 8 sets)
- `addr[0]` = offset (1 bit, ignored for tag matching)

### Lookup Operation (lookup=1, write=0)
- On the next rising clock edge, the module checks all 4 ways of the addressed set for a tag match.
- If a matching valid tag is found: `hit=1`, `hit_data` returns the stored data for that way. The LRU state is updated to mark the hit way as most recently used.
- If no match: `hit=0`, `hit_data=0`.
- `evict` is always 0 on a lookup-only operation.

### Write Operation (write=1)
- The module first checks if the tag already exists in the set (like a lookup).
- If the tag hits an existing valid way: update that way's data with `write_data`, set `hit=1`, `hit_data=write_data`, `evict=0`. Update LRU.
- If the tag misses: allocate a new way.
  - If an invalid (empty) way exists, use it. `hit=0`, `evict=0`.
  - If all ways are valid, evict the LRU way. `hit=0`, `evict=1`, `evict_data` returns the evicted way's data. Store the new tag and data in the evicted way's slot.
  - Update LRU to mark the newly written way as most recently used.

### LRU Policy
- Use a pseudo-LRU or counter-based LRU. Each set maintains a 2-bit age counter per way. On access, the accessed way's counter is set to 3 (most recent). Any other way with a counter >= the accessed way's old counter is decremented by 1. The LRU victim is the way with counter 0.
- On reset, all ways are invalid (empty), age counters are 0, and all outputs are 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- Results (hit, hit_data, evict, evict_data) appear one clock cycle after the operation is requested.
