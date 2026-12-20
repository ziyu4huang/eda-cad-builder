# Problem 207: 16x16 Register File

## Description

16x16 register file with 2 read ports and 1 write port.

## Module Interface

```verilog
module regfile_16x16(
    input clk,\n    input we,\n    input [3:0] ra1,\n    input [3:0] ra2,\n    input [3:0] wa,\n    input [15:0] wd,\n    output [15:0] rd1,\n    output [15:0] rd2
);
    // Your implementation here
endmodule
```

## Specification

16x16 register file with 2 read ports and 1 write port.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
