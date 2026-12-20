# Problem 222: UART RX

## Description

UART receiver, 8N1 format, baud rate = clk/16.

## Module Interface

```verilog
module uart_rx(
    input clk,\n    input rst,\n    input rx,\n    output [7:0] data,\n    output valid
);
    // Your implementation here
endmodule
```

## Specification

UART receiver, 8N1 format, baud rate = clk/16.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
