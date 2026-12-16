# Countdown Timer with Auto-Reload

**Level**: 2 (Sequential Logic)
**Category**: counters

## Problem Description

Design a countdown timer that counts down from a programmable period value to 0. When the counter reaches 0, it generates a one-cycle tick pulse and automatically reloads the period value to start counting again. This produces a periodic tick output.

- On reset, count is loaded with the period value and tick is 0.
- When enabled, count decrements each clock cycle.
- When count reaches 0, tick pulses high for one cycle and count reloads to period on the next cycle.
- When enable is 0, count holds its value and tick is 0.
- For period=5: count sequence is 5, 4, 3, 2, 1, 0 (tick), 5, 4, 3, 2, 1, 0 (tick), ...
- Tick period is (period + 1) clock cycles.

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
