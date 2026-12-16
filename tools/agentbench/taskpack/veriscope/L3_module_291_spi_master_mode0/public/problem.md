# Problem 291: SPI Master (Mode 0, 8-bit)

**Level**: 3 (Module Design)
**Category**: serial_comm

## Problem Description

Implement an SPI master controller operating in Mode 0 (CPOL=0, CPHA=0) for 8-bit transfers.

## Module Interface

```verilog
module spi_master_mode0(
    input clk,
    input rst,
    input start,
    input [7:0] mosi_data,
    input miso,
    output reg sclk,
    output reg mosi,
    output reg cs_n,
    output reg [7:0] rx_data,
    output reg done
);
```

## Specification

- **SPI Mode 0**: CPOL=0, CPHA=0. SCLK idles LOW. Data is sampled on the rising edge of SCLK, and shifted out on the falling edge.
- **Idle state**: `cs_n` = 1, `sclk` = 0, `done` = 0.
- **Transfer sequence** (triggered by `start` when idle):
  1. Assert `cs_n` LOW and place MSB of `mosi_data` on `mosi`.
  2. For each of the 8 bits (MSB first):
     - On the rising edge of `sclk`: sample `miso` into `rx_data` shift register.
     - On the falling edge of `sclk`: shift next bit of `mosi_data` onto `mosi`.
  3. After 8 bits, deassert `cs_n` HIGH and pulse `done` for one clock cycle.
- **Timing**: `sclk` toggles every system clock cycle (sclk period = 2 system clock cycles). The system clock drives the FSM.
- `rx_data` holds the received byte after the transfer completes.
- Active-high synchronous reset.

## Requirements

- Use Verilog-2005 only (no SystemVerilog).
- Synchronous design clocked on `posedge clk`.
