# UART RX FSM

## Description
UART receiver FSM (8N1 format).

## Module Interface

```verilog
module uart_rx_fsm (
    input clk,     input rst,     input rx,     output [7:0] data,     output valid
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `rx`: input/1
- `data`: output/8
- `valid`: output/1

## Functionality

This communication protocol controller should handle framing, timing, and handshaking correctly.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
