# 4-bit Cascadable Counter

**Level**: 2 (Sequential Logic)
**Category**: counters

## Problem Description

Design a 4-bit counter with carry input and carry output for cascading multiple counter stages.

### Behavior:
- The counter increments when both enable AND carry_in are high.
- carry_out is asserted when count reaches 15 (maximum) AND both enable and carry_in are high. This allows cascading: connect carry_out of one stage to carry_in of the next.
- On reset, count is cleared to 0.
- carry_out is a combinational output (not registered).

### Cascading:
For a multi-digit counter, connect carry_out of the lower counter to carry_in of the upper counter. The upper counter only increments when the lower counter rolls over.

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
- carry_out is combinational: carry_out = (count == 4'hF) && enable && carry_in
