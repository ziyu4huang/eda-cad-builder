# Problem 422: SPI NOR Flash Reader

**Level**: 4 (System Design)
**Category**: interface

## Description

Design an SPI NOR flash reader controller. The module sends the standard 03h read command followed by a 24-bit address, then clocks in data bytes from the flash.

## Module Interface

```verilog
module spi_flash_reader(
    input clk,
    input rst,
    input start,
    input [23:0] flash_addr,
    input [3:0] num_bytes,
    output reg [7:0] data_out,
    output reg data_valid,
    output reg busy,
    output reg sclk,
    output reg mosi,
    input miso,
    output reg cs_n
);
```

## Specification

- **SPI Mode 0**: CPOL=0, CPHA=0. Data is sampled on the rising edge of SCLK, shifted out on the falling edge.
- **SCLK generation**: SCLK runs at half the `clk` frequency (toggle SCLK every `clk` cycle). SCLK idles low.
- **Protocol sequence**:
  1. When `start` is asserted and the module is not busy:
     - Assert `cs_n` low (active).
     - Send 8-bit command 8'h03 (read command), MSB first on `mosi`.
     - Send 24-bit address `flash_addr`, MSB first on `mosi`.
     - Receive `num_bytes` data bytes from `miso`, MSB first.
     - For each received byte, pulse `data_valid` high for one `clk` cycle and present the byte on `data_out`.
     - After all bytes are received, deassert `cs_n` (high) and clear `busy`.
  2. `num_bytes` range: 1 to 15 (0 means no data bytes, just send command+address then release cs_n).
- **busy**: Asserted while a transaction is in progress.
- **Reset**: Synchronous active-high. `cs_n` = 1, `sclk` = 0, `busy` = 0, `data_valid` = 0.

## Timing

- All internal logic is synchronous to the rising edge of `clk`.
- MOSI changes on the falling edge of SCLK (when SCLK transitions low).
- MISO is sampled on the rising edge of SCLK (when SCLK transitions high).
