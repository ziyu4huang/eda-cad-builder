# Trailing One Counter

## Description
Count trailing ones in 16-bit data.

## Module Interface

```verilog
module trailing_ones (
    input [15:0] data,     output [4:0] count
);
```

## Port Specification

- `data`: input/16
- `count`: output/5

## Functionality

This counter should count on positive clock edge. Reset should be synchronous and active high.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
