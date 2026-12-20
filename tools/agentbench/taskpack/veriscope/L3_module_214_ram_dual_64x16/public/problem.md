# Problem 214: Dual Port RAM 64x16

## Description

64x16 dual-port RAM with independent read/write on both ports.

## Module Interface

```verilog
module ram_dual_64x16(
    input clk,\n    input we_a,\n    input we_b,\n    input [5:0] addr_a,\n    input [5:0] addr_b,\n    input [15:0] din_a,\n    input [15:0] din_b,\n    output [15:0] dout_a,\n    output [15:0] dout_b
);
    // Your implementation here
endmodule
```

## Specification

64x16 dual-port RAM with independent read/write on both ports.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
