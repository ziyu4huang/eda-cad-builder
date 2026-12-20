# QPSK Modulator

## Description
QPSK modulator.

## Module Interface

```verilog
module qpsk_mod (
    input clk,     input rst,     input [1:0] data,     input data_valid,     output [7:0] i_out,     output [7:0] q_out
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `data`: input/2
- `data_valid`: input/1
- `i_out`: output/8
- `q_out`: output/8

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
