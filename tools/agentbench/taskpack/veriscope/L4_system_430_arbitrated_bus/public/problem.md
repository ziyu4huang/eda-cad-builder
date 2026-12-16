# Problem 430: Arbitrated Bus with 3 Masters and 2 Slaves

**Level**: 4 (System Design)
**Category**: system

## Description

Design a multi-master bus system with 3 bus masters, 2 memory-mapped slaves, round-robin arbitration, and address decoding.

## Module Interface

```verilog
module arb_bus_3m2s(
    input clk,
    input rst,
    input m0_req,
    input [15:0] m0_addr,
    input [7:0] m0_wdata,
    input m0_we,
    output reg [7:0] m0_rdata,
    output reg m0_ack,
    input m1_req,
    input [15:0] m1_addr,
    input [7:0] m1_wdata,
    input m1_we,
    output reg [7:0] m1_rdata,
    output reg m1_ack,
    input m2_req,
    input [15:0] m2_addr,
    input [7:0] m2_wdata,
    input m2_we,
    output reg [7:0] m2_rdata,
    output reg m2_ack
);
```

## Specification

### Address Map
- **Slave 0**: addresses 0x0000 to 0x00FF (256 bytes)
- **Slave 1**: addresses 0x0100 to 0x01FF (256 bytes)
- Addresses outside these ranges produce an acknowledge with read data of 0x00.

### Slave Memory
- Each slave contains 256 bytes of internal memory, initialized to 0 on reset.
- Writes store data at the addressed location.
- Reads return the stored data.

### Round-Robin Arbitration
- The arbiter uses round-robin priority among the 3 masters (m0, m1, m2).
- A 2-bit `last_grant` register tracks which master was last granted access.
- When one or more masters assert their `req` signal, the arbiter selects the next master in round-robin order (starting from `last_grant + 1`, wrapping around).
- The selected master's transaction is processed: the address is decoded to select the appropriate slave, and the read/write operation is performed.
- The granted master receives an `ack` pulse for one clock cycle with valid `rdata` (for reads).
- `last_grant` is updated to the granted master's index.
- If no master requests, no grant is issued and all `ack` signals remain low.

### Transaction Timing
- A request is serviced in a single clock cycle: the master asserts `req` and receives `ack` on the next rising clock edge.
- Masters must hold their `req`, `addr`, `wdata`, and `we` stable until they receive `ack`.
- After receiving `ack`, the master should deassert `req` (or may keep it asserted for another transaction).

### Reset
- On synchronous active-high reset, all slave memories are cleared to 0, all ack signals are low, `last_grant` is set to 2 (so that master 0 has first priority).

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
