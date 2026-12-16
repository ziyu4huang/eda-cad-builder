# Problem 131: 8-bit Bitwise Multiplexer

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Description

Implement an 8-bit bitwise multiplexer where each output bit is independently selected from one of two input sources. Unlike a standard multiplexer with a single select signal, this design uses an 8-bit select vector where each bit controls the selection of the corresponding bit position.

## Module Interface

```verilog
module bitwise_mux_8(
    input [7:0] a,
    input [7:0] b,
    input [7:0] sel,
    output [7:0] result
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `a` (8-bit): First data input
- `b` (8-bit): Second data input
- `sel` (8-bit): Per-bit select control

**Outputs:**
- `result` (8-bit): Multiplexed output

For each bit position `i` (0 to 7):
- When `sel[i] = 0`: `result[i] = a[i]`
- When `sel[i] = 1`: `result[i] = b[i]`

## Examples

- `a = 8'hFF, b = 8'h00, sel = 8'h00`: `result = 8'hFF` (all bits from a)
- `a = 8'hFF, b = 8'h00, sel = 8'hFF`: `result = 8'h00` (all bits from b)
- `a = 8'h0F, b = 8'hF0, sel = 8'hF0`: `result = 8'hFF` (upper nibble from b, lower from a)
- `a = 8'hAA, b = 8'h55, sel = 8'hAA`: `result = 8'h00` (alternating selection)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- This is equivalent to: `result = (a & ~sel) | (b & sel)`
