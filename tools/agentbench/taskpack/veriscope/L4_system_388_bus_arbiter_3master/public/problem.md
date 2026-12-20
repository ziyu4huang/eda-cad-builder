# Problem 388: 3-Master Bus Arbiter with Priority and Round-Robin

**Level**: 4 (System Design)
**Category**: system

## Description

Design a 3-master bus arbiter that combines fixed-priority arbitration for locked (urgent) requests with round-robin arbitration for normal requests. Supports split transactions via the lock mechanism.

## Module Interface

```verilog
module bus_arbiter_3m(
    input clk,
    input rst,
    input [2:0] req,
    output reg [2:0] bus_grant,
    output reg bus_busy,
    input [2:0] lock
);
```

## Specification

### Ports
- `req[2:0]`: Request lines from 3 masters (bit 0 = master 0, bit 1 = master 1, bit 2 = master 2)
- `bus_grant[2:0]`: One-hot grant signal (only one bit set at a time, or all zero)
- `bus_busy`: Asserted when bus is granted to a master
- `lock[2:0]`: Lock lines from 3 masters. When a granted master asserts lock, it retains the bus until lock is deasserted.

### Arbitration Scheme
1. **Lock Priority**: If the currently granted master asserts its lock bit, it retains the bus regardless of other requests.
2. **Fixed Priority (Urgent)**: When multiple masters have both `req` and `lock` asserted simultaneously, fixed priority is used: master 0 > master 1 > master 2.
3. **Round-Robin (Normal)**: For non-locked requests, round-robin is used. The arbiter maintains a pointer to the last granted master. It searches from the next master in round-robin order.
4. **Grant Behavior**: Grant is asserted for one cycle per arbitration decision. The granted master must reassert `req` if it needs the bus again (unless it holds `lock`).

### FSM States
- **IDLE**: No master granted. Check for requests.
- **GRANTED**: Bus is assigned to a master. Monitor lock and req.
- **LOCKED**: Current master has lock asserted. Bus remains with it until lock deasserted.

### Timing
- All operations synchronous to rising edge of `clk`.
- `rst` is synchronous active-high. On reset: `bus_grant` = 0, `bus_busy` = 0, round-robin pointer = 0.
- Grant decision takes 1 clock cycle after request.
