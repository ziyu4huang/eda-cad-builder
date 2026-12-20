# Problem 107: Moore FSM Traffic Light

## Description

Simple 2-state traffic light controller (Moore machine). light: 00=red, 01=yellow, 10=green.

## Module Interface

```verilog
module traffic_light_moore(
    input clk,\n    input rst,\n    input sensor,\n    output [1:0] light
);
    // Your implementation here
endmodule
```

## Specification

Simple 2-state traffic light controller (Moore machine). light: 00=red, 01=yellow, 10=green.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
