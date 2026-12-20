# Problem 006: 4-to-1 Multiplexer

## Description

Implement a 4-to-1 multiplexer with 8-bit data inputs.

## Module Interface

```verilog
module mux4to1(
    input [7:0] a,
    input [7:0] b,
    input [7:0] c,
    input [7:0] d,
    input [1:0] sel,
    output [7:0] y
);
    // Your code here
endmodule
```

## Specification

- When `sel = 00`: `y = a`
- When `sel = 01`: `y = b`
- When `sel = 10`: `y = c`
- When `sel = 11`: `y = d`

## Scoring

- Functional correctness: 100%
