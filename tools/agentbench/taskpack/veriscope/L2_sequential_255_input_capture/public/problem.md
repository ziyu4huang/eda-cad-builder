# 8-bit Input Capture Register

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Problem Description

Design an input capture register that latches an 8-bit data bus value when a rising edge is detected on the capture_in signal.

- On a synchronous rising edge of capture_in (capture_in=1 and prev_capture_in=0), captured_data latches the current data_bus value and capture_flag is set to 1.
- capture_flag remains high until reset. It indicates that a capture event has occurred.
- On reset, captured_data is cleared to 0 and capture_flag is cleared to 0.
- When no capture event occurs, captured_data retains its previous value.

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
- Rising edge detection: capture_in & ~prev_capture_in
