# Problem 104: 3-Input Majority Voter

## Description

Implement a 3-input majority voter circuit. The output is 1 when two or more of the three inputs are 1.

## Module Interface

```verilog
module majority3(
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
- Function: `y = (a & b) | (b & c) | (a & c)`
- The output is 1 when at least 2 out of 3 inputs are 1

## Truth Table

| a | b | c | y |
|---|---|---|---|
| 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 |
| 0 | 1 | 0 | 0 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 0 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 0 | 1 |
| 1 | 1 | 1 | 1 |

## Scoring

- Functional correctness: 100%
