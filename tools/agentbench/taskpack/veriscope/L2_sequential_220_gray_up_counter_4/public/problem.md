# Problem 220: 4-bit Gray Code Up Counter

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design a 4-bit up counter that outputs values in Gray code. Internally maintain a 4-bit binary counter and convert it to Gray code for the output.

## Module Interface

```verilog
module gray_up_counter_4(
    input clk, input rst, input enable, output [3:0] gray_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `enable`: 1-bit enable signal; counter increments only when enable is high

**Outputs:**
- `gray_out[3:0]`: 4-bit Gray code output

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, the internal binary counter resets to 0 and `gray_out` becomes 0.
  - If `enable` is high, the internal binary counter increments by 1.
  - If `enable` is low, the counter holds its current value.
- The Gray code conversion is: `gray = binary ^ (binary >> 1)`
- The expected Gray code output sequence (for binary 0 through 15) is:
  0, 1, 3, 2, 6, 7, 5, 4, 12, 13, 15, 14, 10, 11, 9, 8, then wraps to 0.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The binary-to-Gray conversion can be done combinationally using an assign statement
- The counter wraps naturally from 15 back to 0
- Follow standard synchronous design practices
