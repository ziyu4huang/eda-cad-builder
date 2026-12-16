# Input Synchronizer with Edge Detect

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Problem Description

Design a 2-FF synchronizer followed by edge detection logic. The async_in signal is synchronized through two flip-flops to produce sync_out. Additionally, rising and falling edge pulses are generated.

- sync_out: Output of the second synchronizer flip-flop (2-cycle latency from async_in)
- rising: 1-cycle pulse when sync_out transitions from 0 to 1
- falling: 1-cycle pulse when sync_out transitions from 1 to 0

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
- The synchronizer uses two cascaded flip-flops: stage1 <= async_in, stage2 <= stage1
- Edge detection compares current sync_out with its previous value
