# Problem 010: Priority Encoder

## Description

Implement a 4-bit priority encoder.

## Module Interface

```verilog
module priority_encoder(
    input [3:0] in,
    output reg [1:0] out,
    output valid
);
    // Your code here
endmodule
```

## Specification

- Output encodes the highest-priority (most significant) active input
- `in[3]` has highest priority, `in[0]` has lowest
- `valid` is high when any input is active
- When no input is active: `out = 00`, `valid = 0`

## Scoring

- Functional correctness: 100%
