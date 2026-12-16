# Problem 136: Parking Meter FSM

## Description

Parking meter: 5 cents = 10min, 10 cents = 20min.

## Module Interface

```verilog
module parking_meter(
    input clk,\n    input rst,\n    input [1:0] coin,\n    output [3:0] time_left,\n    output expired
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
