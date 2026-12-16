# Problem 290: UART Receiver (8N1)

**Level**: 3 (Module Design)
**Category**: serial_comm

## Problem Description

Implement a UART receiver using 8N1 format (8 data bits, no parity, 1 stop bit). For simplicity, there is no oversampling -- each bit is sampled once per clock cycle (1 bit per clock).

## Module Interface

```verilog
module uart_rx_8n1(
    input clk,
    input rst,
    input rx_in,
    output reg [7:0] rx_data,
    output reg rx_valid
);
```

## Specification

- `rx_in` idles HIGH when no data is being sent.
- A frame starts when `rx_in` goes LOW (start bit).
- Frame format (each bit lasts one clock cycle):
  1. **Start bit**: `rx_in` = 0 (one cycle)
  2. **Data bits**: 8 bits received LSB first (`rx_data[0]` first, `rx_data[7]` last)
  3. **Stop bit**: `rx_in` = 1 (one cycle)
- The receiver samples `rx_in` on each positive clock edge.
- When the start bit is detected (rx_in transitions from idle to 0), the receiver begins capturing data bits on subsequent clock edges.
- After all 8 data bits and the stop bit have been received, `rx_valid` pulses HIGH for exactly one clock cycle and `rx_data` holds the received byte.
- `rx_data` should hold its value until the next byte is received.
- Active-high synchronous reset: when `rst` is high, `rx_data` = 0, `rx_valid` = 0.

## Requirements

- Use Verilog-2005 only (no SystemVerilog).
- Synchronous design clocked on `posedge clk`.
