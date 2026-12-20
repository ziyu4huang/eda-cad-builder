# BCD Up-Down Counter

## Description
BCD counter with up/down control.

## Module Interface

```verilog
module bcd_updown (
    input clk,     input rst,     input up,     output [3:0] count
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `up`: input/1
- `count`: output/4

## Functionality

This counter should count on positive clock edge. Reset should be synchronous and active high.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
