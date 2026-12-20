# Problem 429: Event Logger with Timestamp

**Level**: 4 (System Design)
**Category**: system

## Description

Design an event logger that records events with timestamps into an 8-entry circular buffer. Each log entry stores an 8-bit event code and a 16-bit timestamp. Events can be read back in FIFO order.

## Module Interface

```verilog
module event_logger(
    input clk,
    input rst,
    input [7:0] event_in,
    input event_valid,
    input read_en,
    output reg [7:0] log_data,
    output reg [15:0] log_timestamp,
    output reg log_valid,
    output reg [3:0] log_count,
    output reg overflow
);
```

## Specification

### Timestamp Counter
- A free-running 16-bit counter increments every clock cycle, starting from 0 after reset.
- The counter wraps around from 65535 to 0.

### Circular Buffer
- The buffer has 8 entries, each storing an 8-bit event code and a 16-bit timestamp.
- A write pointer indicates where the next event will be written.
- A read pointer indicates the next event to be read.

### Writing Events
- When `event_valid` is high, the event code from `event_in` is stored at the write pointer position along with the current timestamp value.
- The write pointer advances (modulo 8) after each write.
- `log_count` tracks the number of unread entries (0 to 8).
- If the buffer is full (8 entries) and a new event arrives, the `overflow` flag is set high and remains high until reset. The new event overwrites the oldest entry, and both write and read pointers advance.

### Reading Events
- When `read_en` is high and there are entries to read (`log_count` > 0):
  - `log_data` outputs the event code at the read pointer.
  - `log_timestamp` outputs the timestamp at the read pointer.
  - `log_valid` is asserted high for one cycle.
  - The read pointer advances (modulo 8).
  - `log_count` decrements.
- When `read_en` is high but the buffer is empty, `log_valid` remains low.

### Simultaneous Read and Write
- If `read_en` and `event_valid` are both high in the same cycle and the buffer is not empty, both operations occur: the read completes from the read pointer and the write stores at the write pointer. `log_count` stays the same.
- If `read_en` and `event_valid` are both high and the buffer is empty, only the write occurs (the new event is written but not immediately readable in this cycle). `log_count` increments to 1.

### Reset
- On synchronous active-high reset, all pointers reset to 0, `log_count` is 0, `overflow` is cleared, `log_valid` is low, and the timestamp counter resets to 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
