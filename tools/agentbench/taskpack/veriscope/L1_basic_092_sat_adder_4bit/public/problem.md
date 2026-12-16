# 4-bit Saturating Adder

## Description
4-bit adder with saturation on overflow.

## Module Interface

```verilog
module sat_adder_4bit (
    input [3:0] a,     input [3:0] b,     output [3:0] sum,     output overflow
);
```

## Port Specification

- `a`: input/4
- `b`: input/4
- `sum`: output/4
- `overflow`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
