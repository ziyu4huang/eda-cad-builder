# Problem 320: Dual-Clock Domain Synchronizer with Handshake

**Level**: 3 (Module Design)
**Category**: synchronization

## Description

Design a dual-clock domain data synchronizer that safely transfers 8-bit data from clock domain A to clock domain B using a handshake protocol. The design ensures no data corruption or metastability during clock domain crossing.

## Module Interface

```verilog
module dual_clock_sync(
    input        clk_a,
    input        clk_b,
    input        rst,
    input  [7:0] data_in,
    input        valid_in,
    output [7:0] data_out,
    output       valid_out
);
```

## Specification

- **Domain A** (clk_a): When `valid_in` is pulsed high for one cycle, the module captures `data_in` and initiates a transfer to domain B.
- **Domain B** (clk_b): When the transfer is complete, `valid_out` pulses high for one cycle and `data_out` contains the transferred data.
- **Handshake protocol**:
  1. Domain A captures data and asserts a `req` (request) signal.
  2. The `req` signal is synchronized to domain B using a 2-stage synchronizer.
  3. Domain B captures the data and asserts an `ack` (acknowledge) signal.
  4. The `ack` signal is synchronized back to domain A using a 2-stage synchronizer.
  5. Domain A sees the `ack`, deasserts `req`, completing the handshake.
  6. Domain B sees `req` deasserted, deasserts `ack`.
- The module will ignore new `valid_in` pulses while a transfer is in progress (busy).
- **Reset** (`rst`): Asynchronous active-high reset that clears all state in both domains.
- The data bus is held stable during the transfer so it does not need synchronization.

## Timing

- Domain A operations are synchronous to `clk_a`.
- Domain B operations are synchronous to `clk_b`.
- `rst` is asynchronous active-high.
- Latency depends on clock frequencies; minimum ~4-6 clock cycles total.
