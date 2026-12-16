# UART TX FSM

## Description
UART transmitter FSM (8N1 format).

## Module Interface

```verilog
module uart_tx_fsm (
    input clk,     input rst,     input start,     input [7:0] data,     output tx,     output busy
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `start`: input/1
- `data`: input/8
- `tx`: output/1
- `busy`: output/1

## Functionality

This communication protocol controller should handle framing, timing, and handshaking correctly.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
