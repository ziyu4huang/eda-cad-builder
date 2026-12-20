# LFSR 8-bit Fibonacci

## Description
8-bit Fibonacci LFSR with loadable seed.

## Module Interface

```verilog
module lfsr8_fib (
    input clk,     input rst,     input [7:0] seed,     input load,     output [7:0] out
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `seed`: input/8
- `load`: input/1
- `out`: output/8

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
