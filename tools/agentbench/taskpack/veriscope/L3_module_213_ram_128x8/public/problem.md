# Problem 213: 128x8 Single Port RAM

## Description

128x8 single-port synchronous RAM.

## Module Interface

```verilog
module ram_128x8(
    input clk,\n    input we,\n    input [6:0] addr,\n    input [7:0] din,\n    output [7:0] dout
);
    // Your implementation here
endmodule
```

## Specification

128x8 single-port synchronous RAM.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
