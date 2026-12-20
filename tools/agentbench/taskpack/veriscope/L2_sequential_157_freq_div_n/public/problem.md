# Frequency Divider N

## Description
Programmable frequency divider by N.

## Module Interface

```verilog
module freq_div_n (
    input clk,     input rst,     input [7:0] n,     output clk_out
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `n`: input/8
- `clk_out`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
