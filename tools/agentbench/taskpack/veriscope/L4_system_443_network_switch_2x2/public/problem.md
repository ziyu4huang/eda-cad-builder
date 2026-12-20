# Problem 443: 2x2 Network Packet Switch

**Level**: 4 (System Design)
**Category**: network

## Description

Design a 2x2 packet switch with input queuing. Each input port has a 4-deep FIFO for store-and-forward packet switching. Packets arriving at each input port specify their destination port via the `dest` signal.

## Module Interface

```verilog
module switch_2x2(
    input clk,
    input rst,
    input [7:0] p0_in_data,
    input p0_in_valid,
    input p0_in_dest,
    output wire p0_in_ready,
    input [7:0] p1_in_data,
    input p1_in_valid,
    input p1_in_dest,
    output wire p1_in_ready,
    output reg [7:0] p0_out_data,
    output reg p0_out_valid,
    output reg [7:0] p1_out_data,
    output reg p1_out_valid
);
```

## Specification

### Input Ports
- Each input port accepts 8-bit data with a valid/ready handshake.
- `dest` indicates the target output port (0 or 1).
- Data is accepted when both `valid` and `ready` are high.
- `ready` is deasserted when the input FIFO is full (4 entries).

### Input FIFOs
- Each input port has a 4-entry FIFO that stores {data[7:0], dest[0]}.
- FIFO operates as a standard circular buffer.

### Switching Logic
- Each cycle, the switch examines the head of each input FIFO.
- If only one input wants a given output port, it is granted immediately.
- If both inputs want the same output port (contention), port 0 has priority in odd cycles and port 1 has priority in even cycles (alternating priority, starting with port 0 priority after reset at cycle 1).
- When a packet is forwarded, it is dequeued from the input FIFO.
- The losing port retains its packet in the FIFO for the next cycle.

### Output Ports
- `p0_out_data`/`p0_out_valid`: Data and valid for output port 0.
- `p1_out_data`/`p1_out_valid`: Data and valid for output port 1.
- Output valid is deasserted when no packet is being forwarded to that port.

### Reset Behavior
- On `rst` (synchronous, active-high), all FIFOs are cleared, outputs are deasserted, and the priority counter resets to 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- Input handshake: data is captured on the clock edge when both valid and ready are high.
- Output data appears one cycle after the switching decision.
