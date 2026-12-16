# Programmable Counter

## Description
Programmable counter with loadable maximum value and terminal count.

## Module Interface

```verilog
module prog_counter (
    input clk,     input rst,     input load,     input [7:0] max_val,     output [7:0] count,     output tc
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `load`: input/1
- `max_val`: input/8
- `count`: output/8
- `tc`: output/1

## Functionality

This counter should count on positive clock edge. Reset should be synchronous and active high.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
