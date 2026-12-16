# Dual Clock Counter

## Description
Counter with two clock inputs and selection.

## Module Interface

```verilog
module dual_clk_counter (
    input clk1,     input clk2,     input rst,     input sel,     output [7:0] count
);
```

## Port Specification

- `clk1`: input/1
- `clk2`: input/1
- `rst`: input/1
- `sel`: input/1
- `count`: output/8

## Functionality

This counter should count on positive clock edge. Reset should be synchronous and active high.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
