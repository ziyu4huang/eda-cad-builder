# Problem 391: 8-Source Interrupt Controller

**Level**: 4 (System Design)
**Category**: system

## Description

Design an 8-source interrupt controller with a priority encoder, mask register, pending register, and in-service register (ISR tracking). Supports interrupt acknowledgment and end-of-interrupt signaling.

## Module Interface

```verilog
module intc_8src(
    input clk,
    input rst,
    input [7:0] irq,
    input ack,
    input eoi,
    input [7:0] mask,
    output reg irq_out,
    output reg [2:0] irq_vector,
    output reg [7:0] in_service
);
```

## Specification

### Ports
- `irq[7:0]`: Edge-triggered interrupt request lines (active high pulse). IRQ 0 is highest priority.
- `ack`: CPU acknowledges the interrupt (one-cycle pulse). Clears `irq_out` and moves interrupt from pending to in-service.
- `eoi`: End-of-interrupt signal (one-cycle pulse). Clears the highest-priority in-service bit.
- `mask[7:0]`: Interrupt mask. Bit = 1 means interrupt is masked (disabled).
- `irq_out`: Asserted when an unmasked interrupt is pending and no higher-priority interrupt is in service.
- `irq_vector[2:0]`: The vector number (0-7) of the highest-priority pending unmasked interrupt.
- `in_service[7:0]`: Bit mask showing which interrupts are currently being serviced.

### Internal Registers
- **Pending Register**: Set when an `irq` edge is detected, cleared when acknowledged (`ack`).
- **In-Service Register**: Set when interrupt is acknowledged, cleared on `eoi`.

### Priority
- IRQ 0 is highest priority, IRQ 7 is lowest.
- `irq_out` is only asserted if the highest-priority pending unmasked interrupt has higher priority than the highest-priority in-service interrupt (nested interrupts).

### Edge Detection
- Interrupts are edge-triggered: the rising edge of `irq[n]` sets pending bit n.
- The `irq` input is sampled every clock cycle; a 0->1 transition sets pending.

### Behavior Flow
1. External source pulses `irq[n]`.
2. Pending bit n is set.
3. If bit n is not masked and has higher priority than any in-service interrupt, `irq_out` is asserted and `irq_vector` = n.
4. CPU asserts `ack`: pending bit n is cleared, in-service bit n is set, `irq_out` deasserted.
5. CPU asserts `eoi`: in-service bit n (the highest priority in-service) is cleared.

### Reset
- On `rst` high: all pending cleared, in-service cleared, `irq_out` = 0, `irq_vector` = 0.
