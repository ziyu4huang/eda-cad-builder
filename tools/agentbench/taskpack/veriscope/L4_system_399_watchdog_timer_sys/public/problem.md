# Watchdog Timer System

## Description
Design a configurable watchdog timer system with a kick (pet) input, early warning interrupt at 75% of the timeout value, and a system reset output when the full timeout is reached.

## Module Interface

```verilog
module watchdog_sys (
    input clk,
    input rst,
    input kick,
    input [15:0] timeout_val,
    input enable,
    output reg wdt_interrupt,
    output reg wdt_reset,
    output reg [15:0] counter
);
```

## Behavior

### Reset
- On `rst`, `counter` = 0, `wdt_interrupt` = 0, `wdt_reset` = 0.

### Counting
- When `enable` = 1, the counter increments by 1 each clock cycle.
- When `enable` = 0, the counter is held at 0 and both `wdt_interrupt` and `wdt_reset` are deasserted. The watchdog is effectively disabled.

### Kick (Pet)
- When `kick` is asserted (single-cycle pulse) while enabled, the counter resets to 0 and both `wdt_interrupt` and `wdt_reset` are deasserted.

### Early Warning Interrupt
- When `counter` reaches `(timeout_val * 3) / 4` (i.e., 75% of timeout, using integer arithmetic with the multiply before the divide), `wdt_interrupt` is asserted high and stays high until a kick or reset.
- The 75% threshold is calculated as: `threshold = (timeout_val * 3) >> 2` (multiply by 3, shift right by 2).

### Watchdog Reset
- When `counter` reaches `timeout_val`, `wdt_reset` is asserted high and stays high until a system reset (`rst`) or the watchdog is disabled (`enable` = 0).
- Once `wdt_reset` is asserted, the counter stops incrementing.

### Priority
- `rst` has highest priority.
- `kick` has priority over normal counting.
- A `kick` while `wdt_reset` is asserted does NOT clear `wdt_reset` (only system reset or disable clears it).

## Notes
- Synthesizable Verilog-2005 RTL required.
- `timeout_val` should be at least 4 for meaningful 75% threshold.
