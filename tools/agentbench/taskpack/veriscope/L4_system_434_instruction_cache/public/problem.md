# Problem 434: Direct-Mapped Instruction Cache (8 Lines x 4 Bytes)

**Level**: 4 (System Design)
**Category**: system

## Description

Design a direct-mapped instruction cache with 8 cache lines, where each line stores one 32-bit (4-byte) instruction word. The cache handles PC lookups, returning cached instructions on hits and issuing memory requests on misses.

## Module Interface

```verilog
module icache_8x4(
    input clk,
    input rst,
    input [11:0] pc,
    output reg [31:0] instr_out,
    output reg hit,
    output reg miss,
    output reg [11:0] mem_addr,
    input [31:0] mem_data,
    input mem_valid
);
```

## Specification

### Address Decomposition

The 12-bit PC is word-addressed (each address refers to a 32-bit word):

| Field | Bits | Description |
|-------|------|-------------|
| Tag | pc[11:5] | 7-bit tag field |
| Index | pc[4:2] | 3-bit index selects one of 8 cache lines |
| Byte offset | pc[1:0] | 2-bit byte offset (ignored, word-aligned access) |

### Cache Storage

Each of the 8 cache lines contains:
- **Valid bit**: 1 bit (initially 0)
- **Tag**: 7 bits
- **Data**: 32 bits (one instruction word)

### Operation

The cache operates as a simple state machine with two states: IDLE and WAIT_MEM.

#### IDLE State
1. On each clock cycle, the cache looks up the line selected by `pc[4:2]`.
2. If the line is **valid** and the stored tag matches `pc[11:5]`:
   - `hit` = 1, `miss` = 0
   - `instr_out` = cached data for that line
3. If the line is **invalid** or the tag does **not** match:
   - `hit` = 0, `miss` = 1
   - `mem_addr` = pc (the full 12-bit address is sent to memory)
   - Transition to WAIT_MEM state

#### WAIT_MEM State
1. Wait for `mem_valid` = 1.
2. When `mem_valid` asserts:
   - Store `mem_data` into the cache line selected by `mem_addr[4:2]`
   - Update the tag to `mem_addr[11:5]`
   - Set the valid bit
   - Output `instr_out` = `mem_data`, `hit` = 1, `miss` = 0
   - Return to IDLE state
3. While waiting (`mem_valid` = 0):
   - `hit` = 0, `miss` = 0 (stalled)

### Reset

- On reset, all valid bits are cleared to 0.
- `hit` = 0, `miss` = 0, `instr_out` = 0, `mem_addr` = 0.
- State returns to IDLE.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
