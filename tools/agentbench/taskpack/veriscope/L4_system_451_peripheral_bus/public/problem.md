# Problem 451: APB Bus Interconnect with 4 Peripherals

**Level**: 4 (System Design)
**Category**: bus

## Description

Design an APB (Advanced Peripheral Bus) interconnect that connects one master to 4 slave peripherals. The interconnect performs address decoding to select the appropriate slave and multiplexes responses back to the master.

## Module Interface

```verilog
module apb_interconnect_4(
    input             clk,
    input             rst,
    input  [15:0]     master_addr,    // Master address
    input  [7:0]      master_wdata,   // Master write data
    input             master_write,   // 1=write, 0=read
    input             master_sel,     // APB PSEL
    input             master_enable,  // APB PENABLE
    output [7:0]      master_rdata,   // Read data to master
    output            master_ready    // APB PREADY to master
);
```

## Specification

### Address Map

Each slave has a 4KB (4096 byte) address range:
- **Slave 0**: 0x0000 - 0x0FFF (addr[15:12] == 4'h0)
- **Slave 1**: 0x1000 - 0x1FFF (addr[15:12] == 4'h1)
- **Slave 2**: 0x2000 - 0x2FFF (addr[15:12] == 4'h2)
- **Slave 3**: 0x3000 - 0x3FFF (addr[15:12] == 4'h3)

### Internal Slaves

Each slave contains 16 read/write registers (addressed by addr[3:0]):
- **Slave 0**: General-purpose registers, 1-cycle access, initialized to 0
- **Slave 1**: General-purpose registers, 1-cycle access, initialized to 0
- **Slave 2**: General-purpose registers, 2-cycle access (ready delayed by 1 cycle), initialized to 0
- **Slave 3**: General-purpose registers, 2-cycle access (ready delayed by 1 cycle), initialized to 0

### APB Protocol

Standard APB2 protocol:
1. **Setup phase**: master_sel=1, master_enable=0. Address and write/control signals are set.
2. **Access phase**: master_sel=1, master_enable=1. The slave responds with ready.
3. For slaves 0,1: ready=1 immediately when enable=1 (1-cycle access).
4. For slaves 2,3: ready=1 one cycle after enable=1 (2-cycle access, insert 1 wait state).
5. If address does not map to any slave (addr[15:12] >= 4), ready=1 immediately, rdata=0xFF.

### Reset

- Synchronous active-high reset
- All registers and outputs to 0
