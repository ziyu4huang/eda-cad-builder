# Problem 008: 8-bit Adder

## Description

Implement an 8-bit adder with carry output.

## Module Interface

```verilog
module adder8(
    input [7:0] a,
    input [7:0] b,
    input cin,
    output [7:0] sum,
    output cout
);
    // Your code here
endmodule
```

## Specification

- Compute `{cout, sum} = a + b + cin`
- `a`, `b`: 8-bit inputs
- `cin`: carry input
- `sum`: 8-bit sum output
- `cout`: carry output

## Scoring

- Functional correctness: 100%
