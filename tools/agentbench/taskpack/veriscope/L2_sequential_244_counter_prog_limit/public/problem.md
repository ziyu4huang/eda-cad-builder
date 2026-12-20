# Problem 244: 8-bit Up Counter with Programmable Limit

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design an 8-bit up counter that counts from 0 to a programmable limit value, then wraps back to 0. The counter includes an `at_limit` output that is asserted when the counter reaches the limit value and enable is active.

## Module Interface

```verilog
module counter_prog_limit(
    input clk, input rst, input enable,
    input [7:0] limit,
    output [7:0] count, output at_limit
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `enable`: 1-bit enable signal
- `limit[7:0]`: 8-bit programmable upper limit

**Outputs:**
- `count[7:0]`: 8-bit current counter value
- `at_limit`: 1-bit flag, high when count == limit and enable is high

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: count <= 0
  - Else if `enable` is high:
    - If count >= limit: count <= 0 (wrap)
    - Else: count <= count + 1
- `at_limit` = (count == limit) && enable (combinational output)
- The limit can be changed dynamically; if the current count exceeds the new limit, it wraps to 0 on the next enabled clock edge

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The at_limit signal is combinational (not registered)
- Follow standard synchronous design practices
