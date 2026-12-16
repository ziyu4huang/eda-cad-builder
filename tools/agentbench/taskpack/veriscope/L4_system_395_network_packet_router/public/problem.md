# 4-Port Network Packet Router

## Description
Design a 4-port packet router that receives an incoming byte stream, decodes packet headers to determine the destination port, and forwards the entire packet (header + payload) to the correct output port.

## Module Interface

```verilog
module packet_router_4port (
    input clk,
    input rst,
    input [7:0] in_data,
    input in_valid,
    output reg in_ready,
    output reg [7:0] out_data_0,
    output reg [7:0] out_data_1,
    output reg [7:0] out_data_2,
    output reg [7:0] out_data_3,
    output reg [3:0] out_valid
);
```

## Packet Format

Each packet consists of:
1. **Header byte** (1 byte): `{dest_port[1:0], payload_length[5:0]}`
   - `dest_port[1:0]`: Destination output port (0-3)
   - `payload_length[5:0]`: Number of payload bytes following the header (0-63)
2. **Payload**: `payload_length` bytes of data

## Behavior

- On reset, all outputs are 0. `in_ready` = 1.
- The router is always ready to accept data when idle (`in_ready` = 1).
- When `in_valid` is asserted and `in_ready` is high:
  - The first byte is the header. The router decodes `dest_port` and `payload_length`.
  - The header byte itself is forwarded to the destination output port with `out_valid` asserted for that port.
  - Subsequent `payload_length` bytes (when `in_valid` is asserted) are routed to the same destination port.
  - During packet forwarding, `in_ready` stays high (the router can accept every cycle).
  - `out_valid[dest_port]` is asserted for every byte forwarded (header + each payload byte).
  - After all payload bytes are received, the router returns to idle, ready for the next packet header.
- Only the `out_data_X` corresponding to the active `dest_port` is meaningful when `out_valid[X]` is asserted; other `out_data` ports are don't-care.
- If `in_valid` is deasserted mid-packet, the router waits (holds state) until `in_valid` is reasserted.

## Notes
- Synthesizable Verilog-2005 RTL required.
- The router handles one packet at a time (no interleaving).
