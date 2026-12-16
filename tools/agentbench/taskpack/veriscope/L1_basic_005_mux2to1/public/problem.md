# Problem 005: 2-to-1 Multiplexer

## Description

Implement a 2-to-1 multiplexer that selects between two 8-bit inputs.

## Module Interface

```verilog
module mux2to1(
    input [7:0] a,
    input [7:0] b,
    input sel,
    output [7:0] y
);
    // Your code here
endmodule
```

## Specification

- When `sel = 0`: output `y = a`
- When `sel = 1`: output `y = b`

## Scoring

- Functional correctness: 100%
