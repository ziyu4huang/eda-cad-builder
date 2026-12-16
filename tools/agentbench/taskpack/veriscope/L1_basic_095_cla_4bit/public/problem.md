# Carry-Lookahead Adder 4-bit

## Description
4-bit carry-lookahead adder.

## Module Interface

```verilog
module cla_4bit (
    input [3:0] a,     input [3:0] b,     input cin,     output [3:0] sum,     output cout
);
```

## Port Specification

- `a`: input/4
- `b`: input/4
- `cin`: input/1
- `sum`: output/4
- `cout`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
