# Problem 331: 16-deep 8-bit Ring Buffer

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design a 16-entry, 8-bit wide ring buffer (circular FIFO). The buffer supports simultaneous read and write operations and tracks the number of stored elements.

## Module Interface

```verilog
module ring_buffer_16x8(
    input clk,
    input rst,
    input write_en,
    input read_en,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output reg [4:0] count,
    output full,
    output empty
);
```

## Specification

- The ring buffer has 16 entries, each 8 bits wide.
- **Write operation**: When `write_en` is asserted and the buffer is not full, `data_in` is written at the write pointer location. The write pointer advances by one.
- **Read operation**: When `read_en` is asserted and the buffer is not empty, the data at the read pointer location is output on `data_out`. The read pointer advances by one.
- **Simultaneous read/write**: When both `write_en` and `read_en` are asserted, and the buffer is neither full nor empty, both operations occur simultaneously. If the buffer is full, only read occurs. If the buffer is empty, only write occurs.
- **count**: A 5-bit output indicating the number of valid entries currently stored (0 to 16).
- **full**: Asserted when `count` equals 16.
- **empty**: Asserted when `count` equals 0.
- On reset (`rst` high), read and write pointers are cleared to 0, `count` is 0, and `data_out` is 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous, active-high.
- `full` and `empty` are combinational outputs derived from `count`.
