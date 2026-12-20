# Problem 134: Elevator Controller FSM

## Description

Simple 4-floor elevator controller.

## Module Interface

```verilog
module elevator_fsm(
    input clk,\n    input rst,\n    input [2:0] request,\n    output [1:0] current_floor,\n    output moving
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
