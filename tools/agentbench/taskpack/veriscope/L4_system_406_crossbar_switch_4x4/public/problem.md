# Problem 406: 4x4 Crossbar Switch with Arbitration

**Level**: 4 (System Design)
**Category**: interconnect

## Description

Design a 4x4 crossbar switch that connects 4 input ports to 4 output ports with round-robin arbitration. Each input port can request access to any output port. Each output port has an independent round-robin arbiter that selects among competing input requests.

## Module Interface

```verilog
module crossbar_arb_4x4(
    input        clk,
    input        rst,
    // Request signals: req_i[j] means input i requests output j
    input  [3:0] req0,       // input port 0 requests
    input  [3:0] req1,       // input port 1 requests
    input  [3:0] req2,       // input port 2 requests
    input  [3:0] req3,       // input port 3 requests
    // Data inputs
    input  [7:0] data_in0,
    input  [7:0] data_in1,
    input  [7:0] data_in2,
    input  [7:0] data_in3,
    // Grant signals: grant_j[i] means output j grants input i
    output [3:0] grant0,     // output port 0 grants
    output [3:0] grant1,     // output port 1 grants
    output [3:0] grant2,     // output port 2 grants
    output [3:0] grant3,     // output port 3 grants
    // Data outputs
    output [7:0] data_out0,
    output [7:0] data_out1,
    output [7:0] data_out2,
    output [7:0] data_out3,
    // Valid signals
    output [3:0] data_valid  // data_valid[j] = 1 when output j has valid data
);
```

## Specification

### Request/Grant Protocol
- `req_i[j]` = 1 means input port i wants to send data to output port j
- `grant_j[i]` = 1 means output port j is accepting data from input port i
- Each output grants at most one input per cycle (one-hot or zero grant)
- Grant and data_valid are registered outputs (appear one cycle after request)

### Round-Robin Arbitration
- Each output port maintains a 2-bit priority pointer (initialized to 0)
- The arbiter scans from the current priority, wrapping around
- After granting, the priority advances to (granted_input + 1) mod 4
- If no requests, priority stays the same and no grant is issued

### Data Switching
- When output j grants input i: `data_out_j` = `data_in_i` (registered)
- `data_valid[j]` = 1 if any grant is active for output j (registered)
- When no grant: `data_out_j` = 0, `data_valid[j]` = 0

### Reset
- Synchronous active-high reset
- All grants, data outputs, and data_valid cleared
- All priority pointers reset to 0
