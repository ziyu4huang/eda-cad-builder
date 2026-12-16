# Problem 338: UART Transmitter with 8-deep TX FIFO

**Level**: 3 (Module Design)
**Category**: communication

## Description

Design a UART transmitter with an integrated 8-deep FIFO buffer. The transmitter sends data in standard UART format (1 start bit, 8 data bits LSB first, 1 stop bit) at a configurable baud rate.

## Module Interface

```verilog
module uart_fifo_tx(
    input clk,
    input rst,
    input [7:0] tx_data,
    input tx_write,
    input [15:0] baud_div,
    output reg tx_out,
    output tx_fifo_full,
    output tx_fifo_empty
);
```

## Specification

- **FIFO**: 8-entry deep, 8-bit wide. When `tx_write` is asserted and the FIFO is not full, `tx_data` is pushed into the FIFO.
- **Baud rate**: The baud rate is determined by `baud_div`. Each bit period lasts `baud_div + 1` clock cycles. For example, `baud_div = 0` means 1 clock per bit; `baud_div = 15` means 16 clocks per bit.
- **Transmission format**: Idle state is high. When data is available in the FIFO:
  1. **Start bit**: `tx_out` goes low for one bit period.
  2. **Data bits**: 8 data bits transmitted LSB first, each held for one bit period.
  3. **Stop bit**: `tx_out` goes high for one bit period.
  4. After the stop bit, if more data is in the FIFO, transmission begins immediately with the next start bit. Otherwise, `tx_out` remains high (idle).
- **tx_fifo_full**: Asserted when the FIFO has 8 entries.
- **tx_fifo_empty**: Asserted when the FIFO has 0 entries (and no transmission is occurring from a just-dequeued byte).
- On reset (`rst` high), `tx_out` is high (idle), the FIFO is cleared, and the transmitter is idle.
- Writes to the FIFO while it is full are ignored.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous, active-high.
- `tx_fifo_full` and `tx_fifo_empty` reflect the FIFO status (combinational from FIFO count).
