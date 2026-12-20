# Pipeline Hazard Detection and Forwarding Unit

## Description
Design a hazard detection and forwarding unit for a classic 5-stage RISC pipeline (IF, ID, EX, MEM, WB). The unit detects RAW (Read After Write) data hazards, generates forwarding/bypass control signals, and produces stall and flush signals for load-use hazards.

## Module Interface

```verilog
module hazard_unit (
    input clk,
    input rst,
    input [2:0] id_rs1,
    input [2:0] id_rs2,
    input [2:0] ex_rd,
    input [2:0] mem_rd,
    input [2:0] wb_rd,
    input ex_reg_write,
    input mem_reg_write,
    input wb_reg_write,
    input ex_mem_read,
    output reg [1:0] fwd_a,
    output reg [1:0] fwd_b,
    output reg stall,
    output reg flush
);
```

## Port Description

- `id_rs1`, `id_rs2`: Source register addresses from the ID (decode) stage.
- `ex_rd`: Destination register from the EX (execute) stage.
- `mem_rd`: Destination register from the MEM stage.
- `wb_rd`: Destination register from the WB (writeback) stage.
- `ex_reg_write`: Asserted if the EX-stage instruction writes a register.
- `mem_reg_write`: Asserted if the MEM-stage instruction writes a register.
- `wb_reg_write`: Asserted if the WB-stage instruction writes a register.
- `ex_mem_read`: Asserted if the EX-stage instruction is a load (reads memory).

## Forwarding Logic (combinational, registered on clock edge)

`fwd_a` selects the source for operand A:
- `2'b00`: No forwarding, use register file value.
- `2'b01`: Forward from EX stage (EX/MEM pipeline register).
- `2'b10`: Forward from MEM stage (MEM/WB pipeline register).
- `2'b11`: Forward from WB stage.

`fwd_b` selects the source for operand B (same encoding).

### Priority Rules
EX has highest priority, then MEM, then WB. Register 0 is never forwarded (R0 is hardwired zero).

- **EX hazard**: `ex_reg_write && (ex_rd != 0) && (ex_rd == id_rsX)` => fwd = 2'b01
- **MEM hazard** (only if no EX hazard): `mem_reg_write && (mem_rd != 0) && (mem_rd == id_rsX)` => fwd = 2'b10
- **WB hazard** (only if no EX or MEM hazard): `wb_reg_write && (wb_rd != 0) && (wb_rd == id_rsX)` => fwd = 2'b11

## Load-Use Hazard Detection

If the EX-stage instruction is a load (`ex_mem_read` = 1) and the load destination matches either source of the ID-stage instruction:
- `ex_mem_read && ((ex_rd == id_rs1) || (ex_rd == id_rs2)) && (ex_rd != 0)`
- Assert `stall` = 1 (freeze IF and ID stages).
- Assert `flush` = 1 (insert bubble in EX stage).

When no load-use hazard: `stall` = 0, `flush` = 0.

## Timing
All outputs (`fwd_a`, `fwd_b`, `stall`, `flush`) are registered (updated on the rising edge of clk). On reset, all outputs are 0.

## Notes
- Synthesizable Verilog-2005 RTL required.
- R0 (address 3'b000) is hardwired to zero and never forwarded.
