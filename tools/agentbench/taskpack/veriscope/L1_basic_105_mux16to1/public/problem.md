# Problem 105: 16-to-1 Multiplexer

## Description

Implement a 16-to-1 multiplexer. The 4-bit select signal chooses one of the 16 data input bits to route to the output.

## Module Interface

```verilog
module mux16to1(
    input [15:0] in,
    input [3:0] sel,
    output y
);
    // Your code here
endmodule
```

## Specification

- Inputs: `in` (16-bit data input), `sel` (4-bit select)
- Output: `y` (1-bit)
- Function: `y = in[sel]`
- When `sel = 0`, output `in[0]`; when `sel = 1`, output `in[1]`; ...; when `sel = 15`, output `in[15]`

## Examples

| in (16-bit hex) | sel | y |
|-----------------|-----|---|
| 16'hFFFF        | 0   | 1 |
| 16'h0000        | 7   | 0 |
| 16'h0001        | 0   | 1 |
| 16'h0001        | 1   | 0 |
| 16'h8000        | 15  | 1 |
| 16'hAAAA        | 1   | 1 |
| 16'hAAAA        | 0   | 0 |

## Scoring

- Functional correctness: 100%
