# Problem 214: Watchdog Timer (8-bit)

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design an 8-bit watchdog timer that counts down from a programmable timeout value. If the timer reaches zero without being "kicked" (refreshed), it asserts an expired flag that stays high until the timer is kicked or reset. The kick signal reloads the counter with the timeout value and clears the expired flag.

## Module Interface

```verilog
module watchdog_timer(
    input clk, input rst, input kick, input [7:0] timeout_val, output expired
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `kick`: 1-bit signal to reload the timer and clear expired
- `timeout_val[7:0]`: 8-bit timeout value to load into the counter

**Outputs:**
- `expired`: 1-bit flag, goes high when the counter reaches 0 and stays high until kicked or reset

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: counter loads `timeout_val`, expired clears to 0.
  - Else if `kick` is high: counter loads `timeout_val`, expired clears to 0.
  - Else if `expired` is low (timer still running):
    - If counter == 0: expired is set to 1.
    - Else: counter decrements by 1.
  - When expired is high, counter and expired hold their values (expired stays high, counter stays at 0).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The kick signal has the same priority as reset (both reload the counter)
- Follow standard synchronous design practices
