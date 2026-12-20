# SPI Mode 0 FSM

## Description
SPI master FSM (Mode 0: CPOL=0, CPHA=0).

## Module Interface

```verilog
module spi_mode0_fsm (
    input clk,     input rst,     input start,     input [7:0] mosi_data,     input miso,     output sclk,     output mosi,     output ss,     output done
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `start`: input/1
- `mosi_data`: input/8
- `miso`: input/1
- `sclk`: output/1
- `mosi`: output/1
- `ss`: output/1
- `done`: output/1

## Functionality

This communication protocol controller should handle framing, timing, and handshaking correctly.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
