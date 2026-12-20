# Problem 149: Barrel Shift Register

## Description

Barrel shifter with rotate option.

## Module Interface

```verilog
module barrel_shift_reg(
    input clk,\n    input rst,\n    input [2:0] shift,\n    input rotate,\n    input [7:0] din,\n    output [7:0] dout
);
    // Your implementation here
endmodule
```

## Requirements

- Implement according to specification
- Use synthesizable Verilog/SystemVerilog
- Test thoroughly

## Scoring

- Functional correctness: 100%
