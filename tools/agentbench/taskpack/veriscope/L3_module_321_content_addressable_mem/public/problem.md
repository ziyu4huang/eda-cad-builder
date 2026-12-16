# Problem 321: 4-Entry 8-bit Content Addressable Memory (CAM)

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design a 4-entry Content Addressable Memory (CAM) where each entry stores 8 bits. A CAM performs a parallel search across all entries to find the address of a matching value.

## Module Interface

```verilog
module cam_4x8(
    input        clk,
    input        rst,
    input        write_en,
    input  [1:0] write_addr,
    input  [7:0] write_data,
    input  [7:0] search_data,
    output       match,
    output [1:0] match_addr
);
```

## Specification

- The CAM has 4 entries, each 8 bits wide, plus a valid bit per entry.
- **Write operation**: On the rising edge of `clk`, when `write_en` is high, write `write_data` to the entry at `write_addr` and mark that entry as valid.
- **Search operation**: The search is **combinational** (continuously active). The `search_data` input is compared against all valid entries simultaneously.
  - If any valid entry matches `search_data`, `match` is asserted high and `match_addr` outputs the address of the matching entry.
  - If multiple entries match, the **lowest** address takes priority.
  - If no valid entry matches, `match` is low and `match_addr` is 0.
- **Reset** (`rst`): Synchronous active-high reset that invalidates all entries (clears valid bits). The data contents are undefined after reset.
- Valid bits: Each entry has an associated valid bit. Only valid entries participate in the search. After reset, all entries are invalid.

## Timing

- Write is synchronous to the rising edge of `clk`.
- Search (match/match_addr) is combinational based on current memory contents and `search_data`.
- `rst` is synchronous active-high.
