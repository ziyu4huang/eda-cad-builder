# Problem 135: Washing Machine FSM

## Description

Washing machine with states: idle, fill, wash, rinse, spin, done.

## Module Interface

```verilog
module washing_machine(
    input clk,\n    input rst,\n    input start,\n    input [1:0] mode,\n    output [2:0] state,\n    output done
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
