# Problem 234: Fibonacci Sequence Counter

**Level**: 2 (Sequential Logic)
**Category**: arithmetic_sequential

## Description

Design a sequential circuit that generates the Fibonacci sequence: 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 233, ... The circuit outputs the current Fibonacci number and advances to the next value when enabled. An overflow flag is asserted when the next value would exceed 255 (the maximum 8-bit value), and the counter stops advancing.

## Module Interface

```verilog
module fibonacci_counter(
    input clk, input rst, input enable,
    output [7:0] fib_val, output overflow
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `enable`: 1-bit enable signal to advance the sequence

**Outputs:**
- `fib_val[7:0]`: 8-bit current Fibonacci value
- `overflow`: 1-bit flag, high when the next Fibonacci value would exceed 255

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: prev <= 0, current <= 1, overflow <= 0.
  - Else if `enable` is high and `overflow` is low:
    - Compute next = prev + current.
    - If next > 255: set overflow to 1, do not advance (current and prev hold).
    - Else: prev <= current, current <= next.
- `fib_val` = current.
- Sequence output when enabled every cycle: 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 233, then overflow (since 144+233=377 > 255).
- After overflow, the counter stops; fib_val holds at 233 and overflow stays high until reset.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The first output after reset is 1 (current = 1)
- Use a wider internal sum (9 bits) to detect overflow before it happens
- Follow standard synchronous design practices
