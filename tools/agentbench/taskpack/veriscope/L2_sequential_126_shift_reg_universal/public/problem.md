# Problem 126: Universal Shift Register

## Description

8-bit universal shift register with modes: 00=hold, 01=shift_left, 10=shift_right, 11=load.

## Module Interface

```verilog
module shift_reg_universal(
    input clk,\n    input rst,\n    input [1:0] mode,\n    input si,\n    input [7:0] pi,\n    output [7:0] po
);
    // Your implementation here
endmodule
```

## Specification

8-bit universal shift register with modes: 00=hold, 01=shift_left, 10=shift_right, 11=load.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
