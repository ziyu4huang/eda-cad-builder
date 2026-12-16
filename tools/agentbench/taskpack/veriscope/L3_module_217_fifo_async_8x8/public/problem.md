# Problem 217: Async FIFO 8x8

## Description

8-deep 8-bit asynchronous FIFO with separate write/read clocks.

## Module Interface

```verilog
module fifo_async_8x8(
    input wr_clk,\n    input rd_clk,\n    input rst,\n    input wr_en,\n    input rd_en,\n    input [7:0] din,\n    output [7:0] dout,\n    output full,\n    output empty
);
    // Your implementation here
endmodule
```

## Specification

8-deep 8-bit asynchronous FIFO with separate write/read clocks.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
