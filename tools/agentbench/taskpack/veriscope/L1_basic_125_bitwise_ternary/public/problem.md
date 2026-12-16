# Problem 125: 8-bit Bitwise Ternary Select

## Description

Implement a per-bit ternary selector. For each bit position i (0 to 7), a 2-bit select field chooses from one of three 8-bit inputs.

## Module Interface

```verilog
module bitwise_ternary(
    input [7:0] a,
    input [7:0] b,
    input [7:0] c,
    input [15:0] sel,  // 2 bits per output bit: sel[2*i+1:2*i]
    output [7:0] result
);
```

## Specification

- For each bit position i (0 to 7):
  - `sel[2*i+1:2*i] == 2'b00` → `result[i] = a[i]`
  - `sel[2*i+1:2*i] == 2'b01` → `result[i] = b[i]`
  - `sel[2*i+1:2*i] == 2'b10` → `result[i] = c[i]`
  - `sel[2*i+1:2*i] == 2'b11` → `result[i] = 0` (default)
