# Problem 189: 4-bit Bidirectional Counter

## Description

Design a 4-bit bidirectional (up/down) counter with synchronous reset, enable, and direction control. The counter can count up or down depending on the direction input.

## Module Interface

```verilog
module bidir_counter_4bit (
    input clk,
    input rst,
    input enable,
    input dir,
    output [3:0] count
);
```

## Specification

- On the positive edge of `clk`:
  - If `rst` is asserted, `count` is cleared to 0.
  - Else if `enable` is asserted:
    - If `dir` is 0, `count` increments by 1 (count up).
    - If `dir` is 1, `count` decrements by 1 (count down).
  - Otherwise, `count` holds its current value.
- The counter wraps naturally: 15 + 1 = 0 (up), 0 - 1 = 15 (down).
- Use non-blocking assignments (`<=`) in clocked always blocks.
