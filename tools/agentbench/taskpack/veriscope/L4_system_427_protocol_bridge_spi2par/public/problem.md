# Problem 427: SPI-to-Parallel Bridge

**Level**: 4 (System Design)
**Category**: system

## Description

Design an SPI-to-parallel bridge that receives SPI transactions and presents them as parallel bus operations. The bridge receives 24-bit SPI frames (1 bit command + 7 bits padding + 8 bits address + 8 bits data) and generates parallel bus read/write operations.

## Module Interface

```verilog
module spi2par_bridge(
    input clk,
    input rst,
    input sclk,
    input mosi,
    input ss_n,
    output reg [7:0] data_out,
    output reg [7:0] addr_out,
    output reg write_en,
    input [7:0] data_in,
    output reg read_data_ready
);
```

## Specification

### SPI Protocol
- The bridge operates as an SPI slave.
- Data is sampled from `mosi` on the rising edge of `sclk` when `ss_n` is low.
- MSB is transmitted first.
- Each SPI transaction consists of exactly 24 bits (3 bytes).

### Frame Format (24 bits, MSB first)
- Bit 23: R/W flag (1 = read, 0 = write)
- Bits [22:16]: Reserved (ignored)
- Bits [15:8]: Address (8 bits)
- Bits [7:0]: Write data (8 bits, only meaningful for write operations)

### Operation
- The bridge synchronizes `sclk` and `ss_n` to the system `clk` domain using double flip-flop synchronizers.
- Rising edge of the synchronized `sclk` (while synchronized `ss_n` is low) shifts in one bit from `mosi`.
- A bit counter tracks how many bits have been received.
- When 24 bits have been received:
  - For a **write** (bit 23 = 0): `addr_out` is set to the address field, `data_out` is set to the data field, and `write_en` pulses high for one `clk` cycle.
  - For a **read** (bit 23 = 1): `addr_out` is set to the address field, and `read_data_ready` pulses high for one `clk` cycle. The external device places data on `data_in`.
- When `ss_n` goes high (deselected), the bit counter resets.

### Reset
- On synchronous active-high reset, all outputs are cleared and internal state is reset.

## Timing

- All outputs are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- SPI signals (`sclk`, `mosi`, `ss_n`) are asynchronous to `clk` and must be synchronized.
