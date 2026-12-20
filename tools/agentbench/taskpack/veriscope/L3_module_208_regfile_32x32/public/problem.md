# Problem 208: 32x32 Register File

## Description

32x32 register file (RISC-V style) with 2 read ports, 1 write port. R0 always reads 0.

## Module Interface

```verilog
module regfile_32x32(
    input clk,\n    input we,\n    input [4:0] ra1,\n    input [4:0] ra2,\n    input [4:0] wa,\n    input [31:0] wd,\n    output [31:0] rd1,\n    output [31:0] rd2
);
    // Your implementation here
endmodule
```

## Specification

32x32 register file (RISC-V style) with 2 read ports, 1 write port. R0 always reads 0.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
