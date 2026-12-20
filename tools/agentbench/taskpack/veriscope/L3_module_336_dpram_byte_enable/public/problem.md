# Problem 336: Dual-Port RAM 64x32 with Byte Enables

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design a true dual-port RAM with 64 entries of 32 bits each. Each port has independent address, data, write enable, and byte enable signals.

## Module Interface

```verilog
module dpram_64x32_be(
    input clk,
    input [5:0] addr_a,
    input [5:0] addr_b,
    input [31:0] data_in_a,
    input [31:0] data_in_b,
    input we_a,
    input we_b,
    input [3:0] be_a,
    input [3:0] be_b,
    output reg [31:0] data_out_a,
    output reg [31:0] data_out_b
);
```

## Specification

- The RAM has 64 locations, each 32 bits wide. All locations are initialized to 0.
- **Port A** and **Port B** operate independently and simultaneously on the same clock edge.
- **Write enable** (`we_a`/`we_b`): When asserted, a write operation occurs for the corresponding port.
- **Byte enables** (`be_a[3:0]`/`be_b[3:0]`): Each bit controls writing of one byte within the 32-bit word:
  - `be[0]` controls bits [7:0] (least significant byte)
  - `be[1]` controls bits [15:8]
  - `be[2]` controls bits [23:16]
  - `be[3]` controls bits [31:24] (most significant byte)
  - A byte is only written when both `we` and the corresponding `be` bit are asserted.
- **Read**: Both ports always read. `data_out_a` and `data_out_b` are registered outputs of the data at `addr_a` and `addr_b`, respectively. The read occurs on the rising clock edge (synchronous read).
- **Read-after-write on same port**: If a port writes and reads the same address in the same cycle, the output reflects the newly written data (write-first behavior).
- **Write collision**: If both ports write to the same address on the same cycle, port A takes priority. Port A's written data is stored, and port B's write to the conflicting bytes is ignored.
- **Read on port while other port writes same address**: The reading port sees the old data (before the write by the other port), unless port A write-first behavior applies to port A's own read.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- No reset signal; memory initializes to all zeros.
