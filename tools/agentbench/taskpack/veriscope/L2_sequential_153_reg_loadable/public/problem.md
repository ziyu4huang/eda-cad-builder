# Problem 153: Loadable 8-bit Register

## Description

8-bit register with load enable.

## Module Interface

```verilog
module reg_loadable(
    input clk,\n    input rst,\n    input load,\n    input [7:0] din,\n    output [7:0] dout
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
