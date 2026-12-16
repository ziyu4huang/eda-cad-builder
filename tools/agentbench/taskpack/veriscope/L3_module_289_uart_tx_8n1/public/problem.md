# Problem 289: UART Transmitter (8N1)

**Level**: 3 (Module Design)
**Category**: serial_comm

## Problem Description

Implement a UART transmitter using 8N1 format (8 data bits, no parity, 1 stop bit). For simplicity, there is no baud rate divider -- each bit is transmitted for exactly one clock cycle.

## Module Interface

```verilog
module uart_tx_8n1(
    input clk,
    input rst,
    input tx_start,
    input [7:0] tx_data,
    output reg tx_out,
    output reg tx_busy
);
```

## Specification

- `tx_out` idles HIGH when not transmitting.
- When `tx_start` is asserted (and `tx_busy` is 0), capture `tx_data` and begin transmission on the next clock edge.
- Transmission frame (each bit lasts one clock cycle):
  1. **Start bit**: `tx_out` = 0 (one cycle)
  2. **Data bits**: 8 bits transmitted LSB first (`tx_data[0]` first, `tx_data[7]` last)
  3. **Stop bit**: `tx_out` = 1 (one cycle)
- `tx_busy` is HIGH during the entire transmission (start bit through stop bit), LOW when idle.
- After the stop bit, `tx_busy` goes LOW and the transmitter is ready for a new byte.
- Active-high synchronous reset: when `rst` is high, `tx_out` = 1, `tx_busy` = 0.

## Requirements

- Use Verilog-2005 only (no SystemVerilog).
- Synchronous design clocked on `posedge clk`.
