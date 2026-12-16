# Problem 146: CRC Generator

## Description

8-bit CRC generator (polynomial: x^8 + x^2 + x + 1).

## Module Interface

```verilog
module crc_gen(
    input clk,\n    input rst,\n    input [7:0] data,\n    input valid,\n    output [7:0] crc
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
