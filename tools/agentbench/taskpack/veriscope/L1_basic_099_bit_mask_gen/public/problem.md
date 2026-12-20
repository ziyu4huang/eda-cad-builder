# Bit Mask Generator

## Description
Generate bit mask starting at position 'start' with 'length' bits.

## Module Interface

```verilog
module bit_mask_gen (
    input [2:0] start,     input [2:0] length,     output [7:0] mask
);
```

## Port Specification

- `start`: input/3
- `length`: input/3
- `mask`: output/8

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
