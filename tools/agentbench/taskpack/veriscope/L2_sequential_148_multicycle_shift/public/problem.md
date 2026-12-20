# Problem 148: Multi-Cycle Shift Register

## Description

Shift register that shifts by variable amount (0-7) per cycle.

## Module Interface

```verilog
module multicycle_shift(
    input clk,\n    input rst,\n    input [2:0] shift_amt,\n    input [7:0] din,\n    output [7:0] dout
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
