# Problem 140: Prescaler Counter

## Description

Clock prescaler with configurable division ratio (2-128).

## Module Interface

```verilog
module prescaler(
    input clk,\n    input rst,\n    input [2:0] div,\n    output clk_out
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
