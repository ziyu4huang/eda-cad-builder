# Problem 421: Frequency Counter

**Level**: 4 (System Design)
**Category**: measurement

## Description

Design a frequency counter that measures the frequency of an unknown input signal by counting its rising edges over a programmable gate time window derived from a reference clock.

## Module Interface

```verilog
module freq_counter(
    input clk_ref,
    input rst,
    input signal_in,
    input [15:0] gate_time,
    output reg [31:0] freq_count,
    output reg count_valid
);
```

## Specification

- **Operation**: The counter continuously performs measurement cycles:
  1. Open a gate window that lasts for `gate_time` reference clock cycles.
  2. During the gate window, count rising edges of `signal_in` (synchronize `signal_in` to `clk_ref` domain using a 2-stage synchronizer to detect edges).
  3. When the gate window closes, latch the edge count into `freq_count` and pulse `count_valid` for one `clk_ref` cycle.
  4. Reset the internal edge counter and begin a new measurement cycle.

- **signal_in synchronization**: Use a 2-flip-flop synchronizer on `signal_in`. Detect rising edges on the synchronized version.

- **gate_time**: The number of `clk_ref` cycles the measurement gate is open. Minimum meaningful value is 1. The value is sampled at the start of each measurement cycle.

- **freq_count**: Updated at the end of each gate window with the number of rising edges detected during that window. Holds its value until the next update.

- **count_valid**: Pulsed high for exactly one `clk_ref` cycle when `freq_count` is updated.

- **Reset**: Synchronous active-high to `clk_ref`. Clears `freq_count` to 0, `count_valid` to 0, and resets internal state.

## Timing

- All operations are synchronous to the rising edge of `clk_ref`.
- `signal_in` is asynchronous and must be synchronized before use.
