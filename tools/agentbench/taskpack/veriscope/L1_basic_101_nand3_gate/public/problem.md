# Problem 101: 3-Input NAND Gate

## Description

Implement a 3-input NAND gate. The output should be the logical NAND of three input signals.

## Module Interface

```verilog
module nand3_gate(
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
- Function: `y = ~(a & b & c)`

## Truth Table

| a | b | c | y |
|---|---|---|---|
| 0 | 0 | 0 | 1 |
| 0 | 0 | 1 | 1 |
| 0 | 1 | 0 | 1 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 1 |
| 1 | 0 | 1 | 1 |
| 1 | 1 | 0 | 1 |
| 1 | 1 | 1 | 0 |

## Scoring

- Functional correctness: 100%
