# Problem 322: 2-Way Set-Associative Cache with LRU Replacement

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design a 2-way set-associative cache with LRU (Least Recently Used) replacement policy. The cache has 4 sets, each with 2 ways. The address is 8 bits: the lower 2 bits select the set, the upper 6 bits are the tag.

## Module Interface

```verilog
module lru_cache_2way(
    input        clk,
    input        rst,
    input  [7:0] addr,
    input        lookup,
    output reg   hit,
    output reg [7:0] hit_data,
    input        write_en,
    input  [7:0] write_data
);
```

## Specification

- **Address format**: `addr[7:2]` = tag (6 bits), `addr[1:0]` = set index (2 bits).
- **Cache structure**: 4 sets, each with 2 ways. Each way stores:
  - A valid bit (1 bit)
  - A tag (6 bits)
  - Data (8 bits)
- **Lookup operation** (combinational output, registered state update): When `lookup` is high:
  - Compare `addr[7:2]` (tag) against both ways of the selected set.
  - If a valid way matches the tag: `hit` = 1, `hit_data` = stored data for that way. Update LRU to mark this way as most recently used.
  - If no match: `hit` = 0, `hit_data` = 0.
- **Write operation**: When `write_en` is high (on rising edge of clk):
  - Check if the tag already exists in the set. If so, update that way's data.
  - If not, allocate the LRU way: write the tag and `write_data` to the least recently used way, mark it valid, and update LRU.
- **LRU tracking**: A single bit per set tracks which way was least recently used. On any access (lookup hit or write), the accessed way becomes the most recently used.
- **Reset** (`rst`): Synchronous active-high reset. Clears all valid bits. LRU bits are reset to 0 (way 0 is LRU).
- `lookup` and `write_en` should not both be high at the same time. If they are, `write_en` takes priority.
- `hit` and `hit_data` are updated on the rising edge of `clk` when `lookup` is asserted. They hold their values until the next lookup.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high.
