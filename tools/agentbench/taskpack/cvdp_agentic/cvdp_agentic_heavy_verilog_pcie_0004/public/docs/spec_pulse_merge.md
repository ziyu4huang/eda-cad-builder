# pulse_merge Module Specification

## Module Name

`pulse_merge`

## Description

This module implements a pulse merging mechanism. It takes multiple single-cycle pulse inputs and merges them into a single output pulse stream. The output pulse remains active while there are pending input pulses to be processed.

Each input pulse (1-bit wide) is considered as one unit of "pending work". The module must output a pulse (`pulse_out`) that stays high until all pending pulses are consumed, with one pulse consumed per clock cycle. The module should also expose the current number of pending pulses via `count_out`.

This module does not support backpressure or handshake. It should assume that pulses arrive synchronously with the clock (`clk`).

## Parameters

- `INPUT_WIDTH` (default: 2, must be >= 2)  
  Number of independent pulse input signals.

- `COUNT_WIDTH` (default: 4, must be >= 2)  
  Bit width of the internal counter used to track pending pulses.

## Ports

### Clock and Reset

| Name  | Direction | Width | Description                     |
|-------|-----------|-------|---------------------------------|
| clk   | input     | 1     | Clock signal                    |
| rst   | input     | 1     | Synchronous reset (active high) |

### Pulse Interface

| Name       | Direction | Width            | Description                                      |
|------------|-----------|------------------|--------------------------------------------------|
| pulse_in   | input     | INPUT_WIDTH      | Input vector of single-cycle pulses              |
| count_out  | output    | COUNT_WIDTH      | Current count of pending pulses (for monitoring) |
| pulse_out  | output    | 1                | Output pulse signal (active while count > 0)     |

## Usage Context

In larger systems, this module is typically used to consolidate and extend short pulse events (such as error flags, status indicators, or interrupts) coming from multiple subsystems. Each bit in the `pulse_in` bus usually corresponds to a different source module generating one-cycle pulses that may indicate important events like error conditions or completion notifications.

By merging these pulses into a single output (`pulse_out`), the module ensures that no event is missed by external logic that may sample these signals at lower frequencies or with non-overlapping timing. It also serves as a "pulse extender", converting fast, narrow events into signals that remain active for enough clock cycles to be reliably detected.

This is especially useful in PCIe or DMA-based systems where multiple subsystems can independently report errors or events, and a unified, clean output is needed to trigger higher-level handling logic or software interrupts.

## Example Use Case

If two inputs in `pulse_in` are high in the same clock cycle, the output `pulse_out` must remain high for two cycles, consuming one unit of work per cycle.

This mechanism guarantees that every incoming event is eventually observed, even if multiple events occur at once or back-to-back.
