# Problem 139: Arbiter FSM 4-way

## Description

Round-robin arbiter for 4 requesters.

## Module Interface

```verilog
module arbiter_4way(
    input clk,\n    input rst,\n    input [3:0] req,\n    output [3:0] grant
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
