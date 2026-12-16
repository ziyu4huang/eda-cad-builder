# Problem 123: 8-bit Even Parity Generator

## Description

Implement an even parity generator for an 8-bit data input. The parity bit should be set such that the total number of 1s in the data plus the parity bit is even.

## Module Interface

```verilog
module even_parity_gen(
    input [7:0] data,
    output parity
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `data` (8-bit): Input data byte

**Outputs:**
- `parity` (1-bit): Even parity bit

**Operation:**
- `parity = ^data` (XOR reduction of all data bits)
- If the number of 1s in `data` is odd, `parity` = 1 (making total even)
- If the number of 1s in `data` is even, `parity` = 0 (total remains even)

## Examples

| data     | Number of 1s | parity |
|----------|-------------|--------|
| 00000000 | 0 (even)    | 0      |
| 00000001 | 1 (odd)     | 1      |
| 00000011 | 2 (even)    | 0      |
| 00000111 | 3 (odd)     | 1      |
| 11111111 | 8 (even)    | 0      |
| 10000000 | 1 (odd)     | 1      |
| 10100101 | 4 (even)    | 0      |

## Notes

- This is a purely combinational circuit
- XOR reduction produces 1 if there is an odd number of 1s in the input
- Even parity is commonly used in data communication for error detection
