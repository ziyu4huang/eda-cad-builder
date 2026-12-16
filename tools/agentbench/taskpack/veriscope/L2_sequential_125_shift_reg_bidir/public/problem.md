# Problem 125: Bidirectional Shift Register

## Description

8-bit bidirectional shift register (dir=0: left, dir=1: right).

## Module Interface

```verilog
module shift_reg_bidir(
    input clk,\n    input rst,\n    input dir,\n    input si,\n    output [7:0] po
);
    // Your implementation here
endmodule
```

## Specification

8-bit bidirectional shift register (dir=0: left, dir=1: right).

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
