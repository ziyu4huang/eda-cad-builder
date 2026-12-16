# Problem 419: Wishbone B4 Bus Master

**Level**: 4 (System Design)
**Category**: bus

## Description

Design a Wishbone B4 bus master that supports single-cycle and 4-beat burst read/write transactions.

## Module Interface

```verilog
module wb_master(
    input clk,
    input rst,
    // Control interface
    input start,
    input rw,           // 1=write, 0=read
    input burst,        // 1=4-beat burst, 0=single
    input [15:0] addr,
    input [31:0] wdata,
    output reg [31:0] rdata,
    output reg done,
    output reg busy,
    // Wishbone master interface
    output reg wb_cyc,
    output reg wb_stb,
    output reg wb_we,
    output reg [15:0] wb_adr,
    output reg [31:0] wb_dat_o,
    input [31:0] wb_dat_i,
    input wb_ack,
    output reg [3:0] wb_sel
);
```

## Specification

- **Idle state**: `wb_cyc`, `wb_stb`, `busy`, `done` are all 0. The master waits for `start`.
- **Single transaction**: When `start` is asserted and `burst`=0:
  - Assert `wb_cyc` and `wb_stb`. Set `wb_adr` to `addr`, `wb_we` to `rw`, `wb_sel` to 4'hF.
  - If writing, set `wb_dat_o` to `wdata`.
  - Wait for `wb_ack`. On ack, if reading, capture `wb_dat_i` into `rdata`.
  - Deassert `wb_cyc`/`wb_stb`, assert `done` for one cycle.
- **Burst transaction** (4-beat): When `start` is asserted and `burst`=1:
  - Assert `wb_cyc` for the entire burst. Assert `wb_stb` for each beat.
  - Address increments by 4 for each beat (word-aligned): addr, addr+4, addr+8, addr+12.
  - For writes, `wb_dat_o` = `wdata` (same data for all beats, from the value latched at start).
  - For reads, `rdata` is updated with each acknowledged beat (final value is from last beat).
  - `wb_stb` is held until each beat is acked; after 4 acks, deassert `wb_cyc`/`wb_stb`, assert `done`.
- **busy**: Asserted while a transaction is in progress.
- **done**: Pulsed high for one clock cycle after transaction completes.
- **Reset**: Synchronous active-high. Clears all outputs to 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `start` should only be asserted when `busy` is 0.
