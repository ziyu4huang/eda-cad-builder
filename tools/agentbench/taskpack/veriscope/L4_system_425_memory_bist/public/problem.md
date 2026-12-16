# Problem 425: Memory Built-In Self-Test

**Level**: 4 (System Design)
**Category**: testing

## Description

Design a Memory Built-In Self-Test (BIST) engine that generates March C- test patterns for a 16x8 external SRAM and reports pass or fail.

## Module Interface

```verilog
module mem_bist(
    input clk,
    input rst,
    input start,
    output reg pass,
    output reg fail,
    output reg done,
    output reg busy,
    output reg [3:0] mem_addr,
    output reg [7:0] mem_data_wr,
    input [7:0] mem_data_rd,
    output reg mem_we,
    output reg mem_re
);
```

## Specification

The BIST engine implements a simplified March C- algorithm for a 16-entry, 8-bit wide memory. The March C- test consists of 6 march elements:

1. **M0** (ascending): Write 0x00 to all addresses (addr 0 to 15).
2. **M1** (ascending): For each address 0 to 15: Read and verify 0x00, then write 0xFF.
3. **M2** (ascending): For each address 0 to 15: Read and verify 0xFF, then write 0x00.
4. **M3** (descending): For each address 15 down to 0: Read and verify 0x00, then write 0xFF.
5. **M4** (descending): For each address 15 down to 0: Read and verify 0xFF, then write 0x00.
6. **M5** (ascending): Read and verify 0x00 for all addresses (addr 0 to 15).

### Interface Protocol

- **Memory interface**: The BIST drives `mem_addr`, `mem_data_wr`, `mem_we`, and `mem_re`. It reads from `mem_data_rd`.
  - For a write operation: Assert `mem_we` = 1, set `mem_addr` and `mem_data_wr`. The write completes in one clock cycle.
  - For a read operation: Assert `mem_re` = 1, set `mem_addr`. The read data is available on `mem_data_rd` one clock cycle after `mem_re` is asserted (1-cycle read latency).

- **start**: Begin the BIST when pulsed high. Ignored if `busy` is already asserted.
- **busy**: Asserted during the entire BIST operation.
- **done**: Pulsed high for one clock cycle when the BIST completes.
- **pass**: Asserted (and held) when BIST completes successfully (all reads matched expected values).
- **fail**: Asserted (and held) when BIST detects any mismatch. Once set, remains set.
- **Reset**: Synchronous active-high. Clears all outputs, returns to idle.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- Each memory operation (read or write) takes one clock cycle to initiate. Reads have a 1-cycle latency before data is valid.
