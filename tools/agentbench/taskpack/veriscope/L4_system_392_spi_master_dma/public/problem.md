# Problem 392: SPI Master with DMA

**Level**: 4 (System Design)
**Category**: system

## Description

Design an SPI master that automatically reads data from a memory interface and transmits it over SPI. Supports configurable clock polarity (CPOL) and clock phase (CPHA).

## Module Interface

```verilog
module spi_master_dma(
    input clk,
    input rst,
    input start,
    input [7:0] mem_base,
    input [3:0] transfer_len,
    input cpol,
    input cpha,
    output reg sclk,
    output reg mosi,
    input miso,
    output reg ss_n,
    output reg done,
    output reg busy,
    output reg [7:0] mem_addr,
    input [7:0] mem_data,
    output reg mem_re
);
```

## Specification

### Operation
1. When `start` is pulsed while not busy, latch `mem_base`, `transfer_len`, `cpol`, `cpha`.
2. Assert `ss_n` low (active).
3. For each byte (from 0 to transfer_len-1):
   a. Read byte from memory: `mem_addr` = `mem_base` + byte_index, `mem_re` = 1
   b. Wait one cycle for memory data to be valid.
   c. Transmit 8 bits MSB-first on `mosi`, generating `sclk` according to CPOL/CPHA.
4. After all bytes transmitted, deassert `ss_n`, assert `done` for one cycle.

### SPI Clock Modes
- CPOL=0, CPHA=0 (Mode 0): SCLK idle low, data captured on rising edge, shifted on falling edge.
- CPOL=0, CPHA=1 (Mode 1): SCLK idle low, data shifted on rising edge, captured on falling edge.
- CPOL=1, CPHA=0 (Mode 2): SCLK idle high, data captured on falling edge, shifted on rising edge.
- CPOL=1, CPHA=1 (Mode 3): SCLK idle high, data shifted on falling edge, captured on rising edge.

### SPI Clock Timing
- SCLK runs at clk/4 (2 system clocks per SCLK half-period).
- Data is set up on MOSI before the capture edge.

### Edge Cases
- If `transfer_len` = 0, assert `done` immediately without SPI activity.
- `start` is ignored while busy.

### Reset
- `ss_n` = 1 (deasserted), `sclk` = CPOL value, `mosi` = 0, `done` = 0, `busy` = 0.

### Timing
- All operations synchronous to rising edge of `clk`.
- `rst` is synchronous active-high.
