# Problem 154: Register with Byte Enable

## Description

32-bit register with 4 byte-enable signals.

## Module Interface

```verilog
module reg_byte_en(
    input clk,\n    input rst,\n    input [3:0] be,\n    input [31:0] din,\n    output [31:0] dout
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
