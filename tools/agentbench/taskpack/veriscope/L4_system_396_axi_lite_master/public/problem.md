# AXI4-Lite Master Interface

## Description
Design an AXI4-Lite master interface that can perform single read and write transactions. The master receives a command (start, address, data, read/write) from a simple interface and performs the corresponding AXI4-Lite transaction with proper handshaking.

## Module Interface

```verilog
module axi_lite_master (
    input clk,
    input rst,
    // Command interface
    input start,
    input rw,              // 1 = write, 0 = read
    input [31:0] addr,
    input [31:0] wdata,
    output reg [31:0] rdata,
    output reg done,
    // AXI4-Lite Write Address Channel
    output reg [31:0] awaddr,
    output reg awvalid,
    input awready,
    // AXI4-Lite Write Data Channel
    output reg [31:0] m_wdata,
    output reg [3:0] wstrb,
    output reg wvalid,
    input wready,
    // AXI4-Lite Write Response Channel
    input [1:0] bresp,
    input bvalid,
    output reg bready,
    // AXI4-Lite Read Address Channel
    output reg [31:0] araddr,
    output reg arvalid,
    input arready,
    // AXI4-Lite Read Data Channel
    input [31:0] m_rdata,
    input [1:0] rresp,
    input rvalid,
    output reg rready
);
```

## Behavior

### Reset
- All outputs deasserted/zero. `done` = 0.

### Write Transaction (rw = 1)
When `start` is pulsed high with `rw` = 1:
1. Assert `awvalid` with the address on `awaddr`. Also assert `wvalid` with write data on `m_wdata` and `wstrb` = 4'b1111 (full word write). Both channels can be asserted simultaneously.
2. When `awready` is received, deassert `awvalid`. When `wready` is received, deassert `wvalid`. These can happen independently or simultaneously.
3. Assert `bready` to accept the write response.
4. When `bvalid` is received, deassert `bready` and assert `done` for one clock cycle.

### Read Transaction (rw = 0)
When `start` is pulsed high with `rw` = 0:
1. Assert `arvalid` with the address on `araddr`.
2. When `arready` is received, deassert `arvalid`.
3. Assert `rready` to accept read data.
4. When `rvalid` is received, capture `m_rdata` into `rdata`, deassert `rready`, and assert `done` for one clock cycle.

### Notes
- `done` is asserted for exactly one clock cycle after transaction completes.
- The master ignores `bresp`/`rresp` (no error handling required).
- `start` is a single-cycle pulse. The master must not accept new commands while a transaction is in progress.
- Synthesizable Verilog-2005 RTL required.
