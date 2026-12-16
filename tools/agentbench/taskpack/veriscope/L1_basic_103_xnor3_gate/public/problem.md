# Problem 103: 3-Input XNOR Gate

## Description

Implement a 3-input XNOR gate. The output is 1 when an even number of inputs are 1 (including zero inputs being 1).

## Module Interface

```verilog
module xnor3_gate(
    input a,
    input b,
    input c,
    output y
);
    // Your code here
endmodule
```

## Specification

- Inputs: `a`, `b`, `c` (1-bit each)
- Output: `y` (1-bit)
- Function: `y = ~(a ^ b ^ c)`
- The output is 1 when an even number of inputs are 1 (0 or 2 inputs high)

## Truth Table

| a | b | c | y |
|---|---|---|---|
| 0 | 0 | 0 | 1 |
| 0 | 0 | 1 | 0 |
| 0 | 1 | 0 | 0 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 0 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 0 | 1 |
| 1 | 1 | 1 | 0 |

## Scoring

- Functional correctness: 100%
