# Programmable Delay Line

## Description
Programmable delay line (1-8 clock cycles).

## Module Interface

```verilog
module prog_delay (
    input clk,     input rst,     input [2:0] delay,     input in,     output out
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `delay`: input/3
- `in`: input/1
- `out`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
