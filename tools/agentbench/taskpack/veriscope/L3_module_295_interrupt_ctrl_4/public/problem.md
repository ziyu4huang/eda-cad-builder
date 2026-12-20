# Problem 295: Edge-Triggered Interrupt Controller (4-source)

**Level**: 3 (Module Design)
**Category**: peripheral

## Description

Design a 4-source edge-triggered interrupt controller. The controller detects rising edges on interrupt request lines, maintains pending status, supports masking, and provides a combined interrupt output.

## Module Interface

```verilog
module interrupt_ctrl_4(
    input clk,
    input rst,
    input [3:0] irq,
    input [3:0] ack,
    input [3:0] mask,
    output reg [3:0] pending,
    output irq_out
);
```

## Specification

- On reset (`rst` high), all `pending` bits are cleared.
- **Edge detection**: A rising edge on `irq[i]` (transition from 0 to 1) sets `pending[i]` to 1, but only if `mask[i]` is 1 (enabled).
- **Acknowledge**: When `ack[i]` is 1, `pending[i]` is cleared.
- **Priority**: If both a rising edge and an acknowledge occur on the same bit in the same cycle, the acknowledge takes priority (pending is cleared).
- **Output**: `irq_out` = OR of all (`pending` AND `mask`) bits. That is, `irq_out = |(pending & mask)`.
- `mask` is a live enable: if a pending interrupt is masked after being set, it remains pending but does not contribute to `irq_out`.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
