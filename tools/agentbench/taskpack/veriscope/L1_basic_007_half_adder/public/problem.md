# Problem 007: Half Adder

## Description

Implement a half adder.

## Module Interface

```verilog
module half_adder(
    input a,
    input b,
    output sum,
    output carry
);
    // Your code here
endmodule
```

## Specification

- `sum = a ^ b`
- `carry = a & b`

## Scoring

- Functional correctness: 100%
