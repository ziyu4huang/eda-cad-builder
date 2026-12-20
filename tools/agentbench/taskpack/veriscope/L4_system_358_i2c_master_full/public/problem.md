# I2C Master Full

## Description
Complete I2C master controller.

## Module Interface

```verilog
module i2c_master_full (
    input clk,     input rst,     input start,     input rw,     input [6:0] addr,     input [7:0] data_in,     output scl,     inout sda,     output [7:0] data_out,     output ack,     output done
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `start`: input/1
- `rw`: input/1
- `addr`: input/7
- `data_in`: input/8
- `scl`: output/1
- `sda`: inout/1
- `data_out`: output/8
- `ack`: output/1
- `done`: output/1

## Functionality

This communication protocol controller should handle framing, timing, and handshaking correctly.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
