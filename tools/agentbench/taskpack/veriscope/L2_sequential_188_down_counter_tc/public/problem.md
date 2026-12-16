# Problem 188: 8-bit Down Counter with Terminal Count

## Description

Design an 8-bit down counter with a synchronous reset and a terminal count output. The counter resets to 255 and counts down when enabled. The terminal count signal indicates when the counter has reached zero and is enabled.

## Module Interface

```verilog
module down_counter_tc (
    input clk,
    input rst,
    input enable,
    output [7:0] count,
    output tc
);
```

## Specification

- On the positive edge of `clk`:
  - If `rst` is asserted, `count` is set to 255.
  - Else if `enable` is asserted, `count` decrements by 1.
  - Otherwise, `count` holds its current value.
- `tc` (terminal count) is a combinational output: `tc = 1` when `count == 0` and `enable == 1`.
- The counter wraps naturally from 0 to 255 when it decrements past zero.
- Use non-blocking assignments (`<=`) in clocked always blocks.
