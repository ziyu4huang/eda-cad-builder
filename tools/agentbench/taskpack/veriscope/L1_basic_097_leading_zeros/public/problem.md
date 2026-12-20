# Leading Zero Counter

## Description
Count leading zeros in 16-bit data.

## Module Interface

```verilog
module leading_zeros (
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
