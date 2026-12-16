# HDLC Framer

## Description
HDLC frame encoder with bit stuffing.

## Module Interface

```verilog
module hdlc_framer (
    input clk,     input rst,     input [7:0] data_in,     input data_valid,     input sof,     input eof,     output [7:0] frame_out,     output frame_valid
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `data_in`: input/8
- `data_valid`: input/1
- `sof`: input/1
- `eof`: input/1
- `frame_out`: output/8
- `frame_valid`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
