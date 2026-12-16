# Problem 216: 16-deep 16-bit FIFO

## Description

16-deep 16-bit synchronous FIFO with full/empty flags.

## Module Interface

```verilog
module fifo_16x16(
    input clk,\n    input rst,\n    input wr_en,\n    input rd_en,\n    input [15:0] din,\n    output [15:0] dout,\n    output full,\n    output empty
);
    // Your implementation here
endmodule
```

## Specification

16-deep 16-bit synchronous FIFO with full/empty flags.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
