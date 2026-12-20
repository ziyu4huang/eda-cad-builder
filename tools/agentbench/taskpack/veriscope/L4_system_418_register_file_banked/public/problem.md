# Problem 418: Banked Register File

**Level**: 4 (System Design)
**Category**: memory

## Description

Design a banked register file containing 2 banks, each with 8 registers of 16-bit width. A bank select signal determines which bank is accessed for both read and write operations.

## Module Interface

```verilog
module regfile_banked(
    input clk,
    input rst,
    input bank_sel,
    input [2:0] rd_addr,
    input [2:0] wr_addr,
    input [15:0] wr_data,
    input we,
    output reg [15:0] rd_data
);
```

## Specification

- **Banks**: 2 banks (bank 0 and bank 1), selected by `bank_sel`.
- **Registers per bank**: 8 registers (addressed by 3-bit address), each 16 bits wide.
- **Write operation**: On the rising edge of `clk`, if `we` is high, `wr_data` is written to the register at `wr_addr` in the bank selected by `bank_sel`.
- **Read operation**: `rd_data` is read from the register at `rd_addr` in the bank selected by `bank_sel`. The read is synchronous (registered on the rising edge of `clk`).
- **Reset**: On `rst` high (synchronous, active-high), all registers in both banks are cleared to 0, and `rd_data` is cleared to 0.
- **Simultaneous read/write**: If a read and write target the same address in the same bank on the same clock edge, the read returns the OLD value (write-after-read behavior).

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
