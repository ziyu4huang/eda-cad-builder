# Circular Shift Register

## Description
8-bit circular shift register.

## Module Interface

```verilog
module circular_shift (
    input clk,     input rst,     input load,     input [7:0] data,     output [7:0] out
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `load`: input/1
- `data`: input/8
- `out`: output/8

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
