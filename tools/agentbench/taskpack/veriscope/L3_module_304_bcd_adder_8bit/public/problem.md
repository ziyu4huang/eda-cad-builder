# Problem 304: 8-Bit BCD Adder

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a combinational 8-bit BCD (Binary-Coded Decimal) adder that adds two 2-digit BCD numbers with a carry-in and produces a 2-digit BCD sum with carry-out.

## Module Interface

```verilog
module bcd_adder_8bit(
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    output [7:0] sum,
    output       cout
);
```

## Specification

- Inputs `a` and `b` are 2-digit BCD numbers: `a[3:0]` is the ones digit, `a[7:4]` is the tens digit. Each nibble ranges from 0 to 9.
- The adder performs BCD addition: `a + b + cin`.
- The result `sum` is a 2-digit BCD number, and `cout` is the carry-out (set when the result exceeds 99).
- BCD correction: If a 4-bit binary addition of a digit pair produces a result greater than 9 or generates a carry, add 6 to that digit to correct it back to valid BCD.
- This is a purely combinational circuit (no clock or reset).

## Example

- `a = 8'h15` (15 BCD), `b = 8'h27` (27 BCD), `cin = 0` -> `sum = 8'h42`, `cout = 0` (15 + 27 = 42)
- `a = 8'h99` (99 BCD), `b = 8'h01` (01 BCD), `cin = 0` -> `sum = 8'h00`, `cout = 1` (99 + 1 = 100)
- `a = 8'h49` (49 BCD), `b = 8'h51` (51 BCD), `cin = 0` -> `sum = 8'h00`, `cout = 1` (49 + 51 = 100)
