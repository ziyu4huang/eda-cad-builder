# Min/Max 3 Numbers

## Description
Find minimum and maximum of three 8-bit numbers.

## Module Interface

```verilog
module min_max_3 (
    input [7:0] a,     input [7:0] b,     input [7:0] c,     output [7:0] min,     output [7:0] max
);
```

## Port Specification

- `a`: input/8
- `b`: input/8
- `c`: input/8
- `min`: output/8
- `max`: output/8

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
