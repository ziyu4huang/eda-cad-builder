# Problem 209: Register File with Forwarding

## Description

8x8 register file with write-to-read forwarding (read during write returns new data).

## Module Interface

```verilog
module regfile_forward(
    input clk,\n    input we,\n    input [2:0] ra1,\n    input [2:0] ra2,\n    input [2:0] wa,\n    input [7:0] wd,\n    output [7:0] rd1,\n    output [7:0] rd2
);
    // Your implementation here
endmodule
```

## Specification

8x8 register file with write-to-read forwarding (read during write returns new data).

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
