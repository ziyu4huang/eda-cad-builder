# Problem 393: Simplified SDRAM-like Memory Controller

**Level**: 4 (System Design)
**Category**: system

## Description

Design a simplified SDRAM-like memory controller with row/column addressing, a row buffer, auto-precharge logic, and a periodic refresh counter. The controller manages a small internal memory array and mimics SDRAM timing behavior.

## Module Interface

```verilog
module sdram_ctrl_simple(
    input clk,
    input rst,
    input req,
    input rw,
    input [15:0] addr,
    input [7:0] wdata,
    output reg [7:0] rdata,
    output reg ready,
    output reg busy
);
```

## Specification

### Address Breakdown (16-bit address)
- Bits [7:0]: Column address (8 bits, 256 columns)
- Bits [15:8]: Row address (8 bits, 256 rows)

### Internal Structure
- **Row Buffer**: 256 bytes representing the currently active row.
- **Memory Array**: 256 x 256 = 65536 bytes internal storage.
- **Active Row Register**: Tracks which row is currently loaded in the row buffer.
- **Row Open Flag**: Indicates if a row is currently active.

### FSM States
1. **IDLE**: Waiting for request. If refresh timer expires, go to REFRESH.
2. **ACTIVATE**: Open a new row. Copies row from memory array to row buffer. Takes 2 cycles (tRCD simulation).
3. **READ**: Read from row buffer at column address. Takes 1 cycle (CAS latency = 1). Assert `ready` with data.
4. **WRITE**: Write to row buffer at column address. Takes 1 cycle. Assert `ready`.
5. **PRECHARGE**: Close the current row. If dirty, write row buffer back to memory array. Takes 2 cycles (tRP simulation).
6. **REFRESH**: Auto-refresh cycle. Close any open row first, then wait 4 cycles. Increment refresh row counter. Return to IDLE.

### Behavior
- **Row Hit**: If requested row matches active row, go directly to READ/WRITE (fast path).
- **Row Miss**: If a different row is needed, PRECHARGE current row, then ACTIVATE new row.
- **Row Closed**: If no row is open, ACTIVATE the requested row.
- `rw` = 0 for read, `rw` = 1 for write.
- `ready` is asserted for one cycle when data is available (read) or write is accepted.
- `busy` is asserted whenever the controller is processing (not IDLE).
- The row buffer is marked dirty on any write. On precharge of a dirty row, contents are written back.

### Refresh
- A refresh counter increments every clock cycle. When it reaches 255 (8-bit counter), a refresh is triggered.
- Refresh closes any open row and waits 4 cycles, then reopens nothing (returns to IDLE with no row active).

### Reset
- On `rst` high: IDLE state, no row open, all outputs deasserted, internal memory initialized to 0.
