# UART Full Duplex

## Description
Full-duplex UART with configurable baud rate.

## Module Interface

```verilog
module uart_full (
    input clk,     input rst,     input [7:0] tx_data,     input tx_start,     input rx,     output tx,     output [7:0] rx_data,     output rx_valid,     output tx_busy
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `tx_data`: input/8
- `tx_start`: input/1
- `rx`: input/1
- `tx`: output/1
- `rx_data`: output/8
- `rx_valid`: output/1
- `tx_busy`: output/1

## Functionality

This communication protocol controller should handle framing, timing, and handshaking correctly.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
