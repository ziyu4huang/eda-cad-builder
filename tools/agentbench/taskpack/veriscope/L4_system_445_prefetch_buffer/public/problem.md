# Problem 445: Instruction Prefetch Buffer

**Level**: 4 (System Design)
**Category**: processor

## Description

Design a 4-entry instruction prefetch buffer that fetches instructions sequentially from memory and provides them to the processor pipeline. It supports branch flushing to redirect the fetch stream.

## Module Interface

```verilog
module prefetch_buf_4(
    input clk,
    input rst,
    output reg [15:0] fetch_addr,
    input branch_taken,
    input [15:0] branch_target,
    output reg [15:0] instr_out,
    output reg instr_valid,
    output reg [15:0] mem_addr,
    input [15:0] mem_data,
    input mem_valid,
    output reg mem_req
);
```

## Specification

### Prefetch Buffer
- 4-entry circular buffer storing 16-bit instructions.
- Each entry has: instruction data [15:0] and a valid bit.

### Sequential Fetch
- The buffer maintains a `next_fetch_addr` that increments by 2 (word-aligned) after each successful fetch.
- When the buffer is not full, it asserts `mem_req` and outputs `mem_addr` = `next_fetch_addr`.
- When `mem_valid` is asserted, the returned `mem_data` is stored in the buffer and `next_fetch_addr` advances by 2.
- `fetch_addr` outputs the address of the next instruction to be consumed (head of buffer).

### Instruction Output
- `instr_out` provides the instruction at the head of the buffer.
- `instr_valid` is asserted when the head entry is valid (buffer is not empty).
- The head entry is consumed (dequeued) each cycle when `instr_valid` is asserted (auto-consume: the processor always consumes when valid).

### Branch Handling
- When `branch_taken` is asserted, the entire buffer is flushed (all entries invalidated).
- `next_fetch_addr` is set to `branch_target`.
- `fetch_addr` is updated to `branch_target`.
- Fetching resumes from the new address on the next cycle.

### Reset Behavior
- On `rst` (synchronous, active-high), the buffer is cleared, `next_fetch_addr` is set to 16'h0000, `mem_req` is deasserted, and outputs are zeroed.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `mem_req` is asserted when the buffer has space and no branch flush is occurring.
- `mem_valid` response is expected one or more cycles after `mem_req`.
