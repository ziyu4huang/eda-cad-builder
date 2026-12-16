# Problem 424: Ring Oscillator Frequency Measurement

**Level**: 4 (System Design)
**Category**: measurement

## Description

Design a module that measures the frequency of a ring oscillator by counting its rising edges over a programmable gate period. This is a single-shot measurement triggered by a start signal.

## Module Interface

```verilog
module ring_osc_counter(
    input clk,
    input rst,
    input osc_in,
    input [15:0] gate_period,
    input start,
    output reg [31:0] osc_count,
    output reg done
);
```

## Specification

- **Idle state**: Module waits for `start` signal. `done` is 0.
- **Measurement**: When `start` is pulsed:
  1. Latch `gate_period` value.
  2. Open a measurement gate for `gate_period` reference clock cycles.
  3. Count rising edges of `osc_in` during the gate window. Use a 2-stage synchronizer on `osc_in` to bring it into the `clk` domain, then detect rising edges.
  4. When the gate window closes, latch the count into `osc_count` and assert `done` for one clock cycle.
- **osc_count**: Holds the result of the last measurement. Updated only when a measurement completes.
- **done**: Pulsed high for exactly one `clk` cycle when a measurement completes. Then returns to idle.
- **Ignoring start during measurement**: If `start` is asserted while a measurement is in progress, it is ignored.
- **Reset**: Synchronous active-high. Clears `osc_count` to 0, `done` to 0, returns to idle.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `osc_in` is asynchronous and must be synchronized.
