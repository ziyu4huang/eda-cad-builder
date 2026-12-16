# Cascadable Counter 8-bit

## Description
8-bit counter with carry-out for cascading.

## Module Interface

```verilog
module cascade_counter (
    input clk,     input rst,     input en,     output [7:0] count,     output cout
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `en`: input/1
- `count`: output/8
- `cout`: output/1

## Functionality

This counter should count on positive clock edge. Reset should be synchronous and active high.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
