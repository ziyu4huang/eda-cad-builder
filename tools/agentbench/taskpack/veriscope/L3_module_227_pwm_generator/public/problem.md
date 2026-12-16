# Problem 227: PWM Generator

## Description

8-bit PWM generator with configurable duty cycle.

## Module Interface

```verilog
module pwm_generator(
    input clk,\n    input rst,\n    input [7:0] duty,\n    output pwm_out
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
