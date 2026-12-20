# Problem 150: Priority Shift Register

## Description

Load highest priority bit first, then shift out.

## Module Interface

```verilog
module priority_shift(
    input clk,\n    input rst,\n    input [7:0] pri_in,\n    input load,\n    output shift_out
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
