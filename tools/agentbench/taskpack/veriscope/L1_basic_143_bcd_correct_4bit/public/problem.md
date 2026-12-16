# Problem 143: 4-bit Adder with BCD Correction

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Implement a BCD (Binary-Coded Decimal) correction module. Given a 5-bit binary sum (the raw result of adding two single BCD digits, potentially with a carry-in), produce a corrected 4-bit BCD digit and a carry-out.

In BCD arithmetic, each digit must be in the range 0-9. If the binary sum exceeds 9, a correction of +6 (equivalent to subtracting 10 from the digit and generating a carry) must be applied.

## Module Interface

```verilog
module bcd_correct_4bit(
    input [4:0] binary_sum,
    output [3:0] bcd_digit,
    output carry_out
);
```

## Specification

**Inputs:**
- `binary_sum` (5-bit): Raw binary sum from adding two BCD digits (range 0 to 19)

**Outputs:**
- `bcd_digit` (4-bit): Corrected BCD digit (always in range 0-9)
- `carry_out` (1-bit): Carry to the next BCD digit position

If `binary_sum > 9`, then `carry_out = 1` and `bcd_digit = binary_sum - 10` (which is equivalent to adding 6 to the lower 4 bits and taking the carry). Otherwise, `carry_out = 0` and `bcd_digit = binary_sum[3:0]`.

## Examples

- `binary_sum = 5`: `bcd_digit = 5`, `carry_out = 0`
- `binary_sum = 9`: `bcd_digit = 9`, `carry_out = 0`
- `binary_sum = 10`: `bcd_digit = 0`, `carry_out = 1`
- `binary_sum = 15`: `bcd_digit = 5`, `carry_out = 1`
- `binary_sum = 18`: `bcd_digit = 8`, `carry_out = 1`
- `binary_sum = 19`: `bcd_digit = 9`, `carry_out = 1`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The input range is 0-19 (sum of two BCD digits 0-9 plus possible carry-in)
- This module is a building block for multi-digit BCD adders
