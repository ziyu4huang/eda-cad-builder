# Problem 145: 16-bit LFSR

## Description

16-bit Linear Feedback Shift Register (maximal length).

## Module Interface

```verilog
module lfsr_16(
    input clk,\n    input rst,\n    input [15:0] seed,\n    input load,\n    output [15:0] out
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
