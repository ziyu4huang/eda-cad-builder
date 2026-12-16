# Problem 390: Full UART System with TX/RX and 8-Deep FIFOs

**Level**: 4 (System Design)
**Category**: system

## Description

Design a complete UART system with transmitter, receiver, and 8-deep FIFOs on both TX and RX sides. The baud rate is configurable via a divider register.

## Module Interface

```verilog
module uart_system(
    input clk,
    input rst,
    input [7:0] tx_data,
    input tx_write,
    input rx_read,
    input [7:0] baud_div,
    output tx_out,
    input rx_in,
    output [7:0] rx_data,
    output rx_valid,
    output tx_full,
    output rx_empty
);
```

## Specification

### UART Protocol
- 8-N-1 format: 1 start bit (low), 8 data bits (LSB first), 1 stop bit (high)
- Baud rate determined by `baud_div`: the baud clock ticks once every `baud_div + 1` system clock cycles.
- Idle line state is high (1).

### TX Path
1. CPU writes `tx_data` to the TX FIFO by pulsing `tx_write`.
2. The TX FIFO is 8-deep. `tx_full` indicates the FIFO is full.
3. The TX shift register reads from the FIFO when idle and the FIFO is not empty.
4. Transmits start bit, 8 data bits (LSB first), then stop bit on `tx_out`.

### RX Path
1. The RX module monitors `rx_in` for a falling edge (start bit).
2. Samples `rx_in` at the middle of each bit period (half baud period after start detected).
3. After receiving 8 data bits and the stop bit, pushes the byte into the RX FIFO.
4. CPU reads from RX FIFO by asserting `rx_read`. `rx_data` shows the front of the FIFO.
5. `rx_empty` indicates the RX FIFO is empty.
6. `rx_valid` indicates the data on `rx_data` is valid (FIFO not empty).

### FIFO Structure
- 8 entries deep, 8-bit wide.
- Standard read/write pointer with wrap-around.
- Full when write pointer + 1 == read pointer; empty when write pointer == read pointer.

### Reset
- On `rst` high: `tx_out` = 1 (idle), FIFOs empty, all counters cleared.

### Timing
- All operations synchronous to rising edge of `clk`.
- `rst` is synchronous active-high.
