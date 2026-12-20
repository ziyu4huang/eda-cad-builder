# Bit Field Extractor

## Description
Extract bit field from data.

## Module Interface

```verilog
module bit_extract (
    input [15:0] data,     input [3:0] start,     input [3:0] length,     output [15:0] extracted
);
```

## Port Specification

- `data`: input/16
- `start`: input/4
- `length`: input/4
- `extracted`: output/16

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
