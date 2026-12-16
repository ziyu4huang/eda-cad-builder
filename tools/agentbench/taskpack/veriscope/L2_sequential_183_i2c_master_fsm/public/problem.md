# I2C Master FSM

## Description
I2C master controller FSM.

## Module Interface

```verilog
module i2c_master_fsm (
    input clk,     input rst,     input start,     input rw,     input [6:0] addr,     output scl,     inout sda,     output ack
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `start`: input/1
- `rw`: input/1
- `addr`: input/7
- `scl`: output/1
- `sda`: inout/1
- `ack`: output/1

## Functionality

This communication protocol controller should handle framing, timing, and handshaking correctly.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
