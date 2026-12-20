# Bit Parity Generator 16-bit

## Description
Generate even and odd parity for 16-bit data.

## Module Interface

```verilog
module parity_16bit (
    input [15:0] data,     output even_parity,     output odd_parity
);
```

## Port Specification

- `data`: input/16
- `even_parity`: output/1
- `odd_parity`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
