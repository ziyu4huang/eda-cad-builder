# Dual-Edge Detector

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Problem Description

Design a circuit that detects both rising and falling edges of an input signal. The edge_detected output produces a one-cycle pulse whenever signal_in changes value (either 0-to-1 or 1-to-0).

- edge_detected = signal_in XOR prev_signal (registered)
- On reset, prev_signal and edge_detected are cleared to 0.

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
- edge_detected is a registered output (1 cycle latency)
