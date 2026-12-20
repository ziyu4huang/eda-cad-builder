# Problem 133: Door Lock FSM

## Description

3-digit combination lock FSM (code: 1-2-3).

## Module Interface

```verilog
module door_lock_fsm(
    input clk,\n    input rst,\n    input [3:0] code,\n    input enter,\n    output unlock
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
