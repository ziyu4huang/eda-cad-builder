# HDLC Deframer

## Description
HDLC frame decoder with bit destuffing.

## Module Interface

```verilog
module hdlc_deframer (
    input clk,     input rst,     input [7:0] frame_in,     input frame_valid,     output [7:0] data_out,     output data_valid,     output sof,     output eof
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `frame_in`: input/8
- `frame_valid`: input/1
- `data_out`: output/8
- `data_valid`: output/1
- `sof`: output/1
- `eof`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
