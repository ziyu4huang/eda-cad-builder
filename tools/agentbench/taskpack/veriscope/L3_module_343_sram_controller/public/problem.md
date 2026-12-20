# Problem 343: Simple SRAM Controller with Burst Support

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design a simple SRAM controller that interfaces with an internal 256-byte memory array. It supports single and burst read/write operations with a simple handshake protocol.

## Module Interface

```verilog
module sram_ctrl(
    input        clk,
    input        rst,
    input        req,
    input        rw,
    input  [15:0] addr,
    input  [7:0] wdata,
    input  [1:0] burst_len,
    output reg [7:0] rdata,
    output reg   rdata_valid,
    output reg   ready
);
```

## Specification

### Memory

- Internal memory array of 256 bytes (8-bit data, addressed by `addr[7:0]`; upper address bits are ignored).
- Memory is initialized to 0 on reset.

### Control Signals

- **req**: Request signal. When `ready` is high and `req` is asserted, a new transaction begins.
- **rw**: Read/write select. 0 = read, 1 = write. Sampled when `req` is accepted.
- **addr**: Starting address for the transaction. Only the lower 8 bits are used. Sampled when `req` is accepted.
- **wdata**: Write data. For writes, sampled each cycle during the burst. For the first beat, `wdata` is sampled at the same time as `req`.
- **burst_len**: Burst length. 2'b00 = 1 beat, 2'b01 = 2 beats, 2'b10 = 3 beats, 2'b11 = 4 beats. Sampled when `req` is accepted.
- **rdata**: Read data output. Valid when `rdata_valid` is high.
- **rdata_valid**: Asserted for one cycle for each beat of a read transaction. For reads, there is a 1-cycle latency: the first `rdata_valid` appears 1 cycle after `req` is accepted.
- **ready**: High when the controller is idle and can accept a new request. Low during a transaction.

### Transaction Flow

#### Write Transaction:
1. Host asserts `req` while `ready` is high. `rw`=1, `addr`, `wdata`, and `burst_len` are valid.
2. Controller deasserts `ready` and writes `wdata` to `mem[addr]` on the same cycle.
3. For each subsequent beat (if burst), the controller writes `wdata` to the next sequential address on the next cycle. The host must provide new `wdata` each cycle.
4. After all beats are written, `ready` goes high again on the next cycle.

#### Read Transaction:
1. Host asserts `req` while `ready` is high. `rw`=0, `addr`, and `burst_len` are valid.
2. Controller deasserts `ready`.
3. After 1 cycle of latency, the controller outputs `rdata` from `mem[addr]` and asserts `rdata_valid`.
4. For burst reads, `rdata` and `rdata_valid` continue for consecutive addresses on subsequent cycles.
5. After the last beat, `ready` goes high on the next cycle.

### Reset

- On reset (`rst` high), `ready` is 1, `rdata` is 0, `rdata_valid` is 0, and all memory is cleared to 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
