# QPSK Demodulator

## Description
QPSK demodulator.

## Module Interface

```verilog
module qpsk_demod (
    input clk,     input rst,     input [7:0] i_in,     input [7:0] q_in,     input valid_in,     output [1:0] data,     output valid_out
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `i_in`: input/8
- `q_in`: input/8
- `valid_in`: input/1
- `data`: output/2
- `valid_out`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
