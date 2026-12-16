# 2-way Set-Associative Cache

## Description
2-way set-associative cache (LRU replacement).

## Module Interface

```verilog
module cache_2way_set (
    input clk,     input rst,     input [15:0] addr,     input wr_en,     input [31:0] data_in,     output [31:0] data_out,     output hit
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `addr`: input/16
- `wr_en`: input/1
- `data_in`: input/32
- `data_out`: output/32
- `hit`: output/1

## Functionality

Implement cache logic with proper tag matching, data storage, and replacement policy.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
