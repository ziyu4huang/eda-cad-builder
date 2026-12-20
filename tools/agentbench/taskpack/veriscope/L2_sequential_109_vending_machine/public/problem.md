# Problem 109: Vending Machine FSM

## Description

Vending machine FSM. coin: 00=none, 01=5, 10=10. Price=15. Output dispense when paid, change if overpaid.

## Module Interface

```verilog
module vending_machine(
    input clk,\n    input rst,\n    input [1:0] coin,\n    output dispense,\n    output change
);
    // Your implementation here
endmodule
```

## Specification

Vending machine FSM. coin: 00=none, 01=5, 10=10. Price=15. Output dispense when paid, change if overpaid.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
