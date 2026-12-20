# Problem 282: Dual-Port Register File (8x16)

**Level**: 3 (Module Design)
**Category**: register_file

## Description

Design an 8-register by 16-bit register file with two asynchronous read ports and one synchronous write port. Register 0 is hardwired to zero.

## Module Interface

```verilog
module regfile_8x16(
    input         clk,
    input         rst,
    input         we,
    input  [2:0]  waddr,
    input  [15:0] wdata,
    input  [2:0]  raddr1,
    input  [2:0]  raddr2,
    output [15:0] rdata1,
    output [15:0] rdata2
);
```

## Specification

- **8 registers** (R0 through R7), each 16 bits wide.
- **Register 0** is hardwired to zero. Writes to address 0 are ignored. Reads from address 0 always return `16'h0000`.
- **Write port**: Synchronous write on rising edge of `clk` when `we` is asserted. The write is to `regs[waddr] <= wdata`.
- **Read ports**: Two independent asynchronous read ports. `rdata1 = regs[raddr1]`, `rdata2 = regs[raddr2]`. Reads are combinational (no clock delay).
- **Reset**: Synchronous active-high reset. On reset, all registers are cleared to zero.
