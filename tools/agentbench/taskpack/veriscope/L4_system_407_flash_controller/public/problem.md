# Problem 407: Simple NOR Flash Memory Controller

**Level**: 4 (System Design)
**Category**: memory

## Description

Design a simplified NOR flash memory controller with internal 256-byte storage. The controller supports read, write (program), and erase operations through a command interface with a state machine.

## Module Interface

```verilog
module flash_ctrl(
    input        clk,
    input        rst,
    input  [1:0] cmd,        // 00=NOP, 01=READ, 10=WRITE, 11=ERASE
    input  [15:0] addr,      // address (only lower 8 bits used for 256-byte storage)
    input  [7:0] wdata,      // write data
    output [7:0] rdata,      // read data
    output       busy,       // operation in progress
    output       done        // operation complete pulse
);
```

## Specification

### Commands
- `2'b00` (NOP): No operation. Ignored when not busy.
- `2'b01` (READ): Read one byte from addr[7:0]. Takes 2 cycles.
- `2'b10` (WRITE/PROGRAM): Write one byte to addr[7:0]. Takes 4 cycles. NOR flash can only clear bits (AND with existing data).
- `2'b11` (ERASE): Erase a 16-byte sector. Takes 8 cycles. Sets all 16 bytes in the sector to 8'hFF.

### Internal Storage
- 256 bytes of internal memory (reg [7:0] mem[0:255])
- Initialized to all 8'hFF on reset (erased state)

### NOR Flash Behavior
- **Read**: Returns mem[addr[7:0]] after 2-cycle latency
- **Write (Program)**: NOR flash can only change bits from 1 to 0. The write operation performs: mem[addr] = mem[addr] & wdata. Takes 4 cycles.
- **Erase**: Erases a 16-byte sector. Sector = addr[7:4]. All 16 bytes (addr[7:4] concatenated with 0000 through 1111) are set to 8'hFF. Takes 8 cycles.

### State Machine
- **IDLE**: Accept commands when not busy. On valid command (not NOP), transition to operation state, assert `busy`.
- **READ_WAIT**: Wait 2 cycles, then output data on `rdata` and pulse `done`.
- **WRITE_WAIT**: Wait 4 cycles while performing the AND-write, then pulse `done`.
- **ERASE_WAIT**: Wait 8 cycles while erasing the sector, then pulse `done`.
- Commands are ignored while `busy` is asserted.

### Signal Behavior
- `busy` is high during the entire operation
- `done` pulses for exactly one clock cycle when operation completes
- `rdata` holds its value until next read completes
- New commands are only accepted when `busy` is low

### Reset
- Synchronous active-high reset
- All memory set to 8'hFF
- `busy` = 0, `done` = 0, `rdata` = 0
