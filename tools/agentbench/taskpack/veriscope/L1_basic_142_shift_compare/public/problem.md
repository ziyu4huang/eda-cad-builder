# Problem 142: 8-bit Logical vs Arithmetic Shift Right Comparator

**Level**: 1 (Basic Combinational Logic)
**Category**: shifters

## Description

Implement a module that performs both a logical right shift and an arithmetic right shift on an 8-bit input value, and also outputs a flag indicating whether the two results differ.

A logical right shift fills vacated MSBs with zeros. An arithmetic right shift fills vacated MSBs with copies of the sign bit (data[7]).

## Module Interface

```verilog
module shift_compare(
    input [7:0] data,
    input [2:0] shamt,
    output [7:0] logical_result,
    output [7:0] arith_result,
    output differs
);
```

## Specification

**Inputs:**
- `data` (8-bit): The value to be shifted
- `shamt` (3-bit): Shift amount, range 0 to 7

**Outputs:**
- `logical_result` (8-bit): Result of logical right shift (fill MSBs with 0)
- `arith_result` (8-bit): Result of arithmetic right shift (fill MSBs with sign bit)
- `differs` (1-bit): Asserted high when `logical_result` and `arith_result` produce different values

The results differ whenever the data is negative (data[7]=1) and the shift amount is greater than zero, because the sign extension bits added by arithmetic shift will differ from the zero-fill of logical shift.

## Examples

- `data = 8'h7F`, `shamt = 3`: `logical_result = 8'h0F`, `arith_result = 8'h0F`, `differs = 0`
- `data = 8'h80`, `shamt = 2`: `logical_result = 8'h20`, `arith_result = 8'hE0`, `differs = 1`
- `data = 8'hFF`, `shamt = 0`: `logical_result = 8'hFF`, `arith_result = 8'hFF`, `differs = 0`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- For positive numbers or zero shift amount, both shift types produce identical results
