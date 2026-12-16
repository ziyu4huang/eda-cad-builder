# Problem 116: 2-Digit BCD Adder

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Implement a 2-digit BCD (Binary-Coded Decimal) adder. Each 8-bit input encodes two BCD digits: the upper nibble represents the tens digit and the lower nibble represents the ones digit. The module adds the two BCD numbers and produces an 8-bit BCD sum and a carry out signal.

## Module Interface

```verilog
module bcd_adder_2digit(
    input [7:0] a,
    input [7:0] b,
    output [7:0] sum,
    output cout
);
```

## Specification

**Inputs:**
- `a` (8-bit): First BCD number. `a[7:4]` = tens digit (0-9), `a[3:0]` = ones digit (0-9)
- `b` (8-bit): Second BCD number. `b[7:4]` = tens digit (0-9), `b[3:0]` = ones digit (0-9)

**Outputs:**
- `sum` (8-bit): BCD sum of a and b. `sum[7:4]` = tens digit, `sum[3:0]` = ones digit
- `cout` (1-bit): Carry out, asserted when the result is >= 100

The addition is performed digit by digit. If the binary sum of a digit pair exceeds 9, add 6 to correct it back to valid BCD and generate a carry into the next digit.

## Examples

- `a = 8'h25, b = 8'h47`: 25 + 47 = 72, so `sum = 8'h72, cout = 0`
- `a = 8'h09, b = 8'h01`: 09 + 01 = 10, so `sum = 8'h10, cout = 0`
- `a = 8'h99, b = 8'h01`: 99 + 01 = 100, so `sum = 8'h00, cout = 1`
- `a = 8'h99, b = 8'h99`: 99 + 99 = 198, so `sum = 8'h98, cout = 1`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Assume inputs are always valid BCD (each nibble is 0-9)
- Output should be valid after propagation delay
