# Problem 329: Pulse Width Measurement Unit

**Level**: 3 (Module Design)
**Category**: measurement

## Description

Design a pulse width measurement unit that measures the duration of high pulses on an input signal, reporting the width in clock cycles.

## Module Interface

```verilog
module pulse_width_meas(
    input clk,
    input rst,
    input signal_in,
    output reg [15:0] pulse_width,
    output reg pulse_valid
);
```

## Specification

### Input Synchronization
- `signal_in` is asynchronous to `clk`. Use a double-flop synchronizer to synchronize it.
- Edge detection on the synchronized signal determines rising and falling edges.

### Measurement
- When a rising edge is detected on the synchronized signal, a 16-bit counter starts counting from 1.
- The counter increments by 1 on each clock cycle while the signal remains high.
- When a falling edge is detected, the counter value is captured into `pulse_width`, and `pulse_valid` is asserted for exactly one clock cycle.
- If the counter saturates at 16'hFFFF (65535), it stops counting and holds at 16'hFFFF. The width reported when the pulse ends will be 16'hFFFF.

### Output Behavior
- `pulse_width` holds the last measured pulse width and does not change until the next measurement completes.
- `pulse_valid` pulses high for one clock cycle when a new measurement is available.
- After reset, `pulse_width` = 0 and `pulse_valid` = 0.

### Edge Cases
- If `signal_in` is already high when reset deasserts, the measurement starts when the first falling edge is detected (partial pulse, but since no rising edge was seen, it should not produce a valid output). Actually: after reset, the module waits for a rising edge to begin measurement. If the signal is already high, it will detect the falling edge but since no rising edge started the counter, no valid measurement is produced. The next rising edge starts a fresh measurement.
- Very short pulses (1 system clock cycle after synchronization) should be measurable if the synchronized signal shows a single-cycle high pulse.

### Reset
- Synchronous active-high reset.
- Clears counter, outputs, and internal state.

## Timing

- All operations are synchronous to the rising edge of `clk`.
