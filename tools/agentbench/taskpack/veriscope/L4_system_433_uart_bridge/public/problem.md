# Problem 433: UART-to-Memory Bridge

**Level**: 4 (System Design)
**Category**: system

## Description

Design a UART-to-memory bridge that receives serial commands over a UART interface to read and write an external memory. The bridge contains a UART receiver and transmitter, a command parser, and a memory interface controller.

## Module Interface

```verilog
module uart_mem_bridge(
    input clk,
    input rst,
    input rx_in,
    output reg tx_out,
    output reg [7:0] mem_addr,
    input [7:0] mem_rdata,
    output reg [7:0] mem_wdata,
    output reg mem_we,
    output reg mem_re
);
```

## Specification

### UART Configuration
- Baud rate: configurable via parameter `CLKS_PER_BIT` (default 8)
- 8 data bits, no parity, 1 stop bit (8N1)
- LSB transmitted first
- Idle state of `rx_in` and `tx_out` is high (1)

### UART Receiver
- Detect the start bit (falling edge of rx_in from idle)
- Sample each bit at the middle of the bit period
- After receiving 8 data bits and the stop bit, the byte is available
- On reset, the receiver is idle

### UART Transmitter
- Send start bit (low), 8 data bits (LSB first), stop bit (high)
- Each bit is held for `CLKS_PER_BIT` clock cycles
- On reset, tx_out is high (idle)

### Command Protocol
The bridge accepts 2-byte or 3-byte commands:

**Read command** (2 bytes):
1. Command byte: 8'h52 (ASCII 'R')
2. Address byte: 8-bit memory address

Response: The bridge reads memory at the given address and transmits the data byte back over UART.

**Write command** (3 bytes):
1. Command byte: 8'h57 (ASCII 'W')
2. Address byte: 8-bit memory address
3. Data byte: 8-bit data to write

Response: The bridge writes the data to memory at the given address and transmits 8'h4F (ASCII 'O') as acknowledgment.

### Memory Interface
- For a read: assert `mem_re` with `mem_addr` for one clock cycle. `mem_rdata` is valid combinationally.
- For a write: assert `mem_we` with `mem_addr` and `mem_wdata` for one clock cycle.

### State Machine
1. **IDLE**: Wait for a command byte from UART receiver.
2. On receiving 'R' (0x52): transition to wait for address byte, then perform read, then transmit response.
3. On receiving 'W' (0x57): transition to wait for address byte, then wait for data byte, then perform write, then transmit 'O' (0x4F).
4. Invalid command bytes are ignored (return to IDLE).

### Reset
- On synchronous active-high reset, tx_out goes high, all memory control signals are deasserted, and the module returns to idle.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
