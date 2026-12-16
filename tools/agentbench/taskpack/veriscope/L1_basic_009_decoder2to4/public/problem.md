# Problem 009: 2-to-4 Decoder

## Description

Implement a 2-to-4 decoder with enable.

## Module Interface

```verilog
module decoder2to4(
    input [1:0] in,
    input en,
    output [3:0] out
);
    // Your code here
endmodule
```

## Specification

- When `en = 1`: exactly one bit of `out` is high based on `in`
  - `in=00`: `out=0001`
  - `in=01`: `out=0010`
  - `in=10`: `out=0100`
  - `in=11`: `out=1000`
- When `en = 0`: `out = 0000`

## Scoring

- Functional correctness: 100%
