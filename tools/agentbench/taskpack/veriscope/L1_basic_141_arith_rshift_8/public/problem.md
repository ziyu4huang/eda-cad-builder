# Problem 141: 8-bit Arithmetic Right Shift

**Level**: 1 (Basic Combinational Logic)
**Category**: shifters

## Description

Implement an 8-bit arithmetic right shift unit. Unlike a logical right shift which fills vacated MSBs with zeros, an arithmetic right shift fills vacated MSBs with copies of the original sign bit (data[7]). This preserves the sign of two's complement numbers during division by powers of two.

## Module Interface

```verilog
module arith_rshift_8(
    input [7:0] data,
    input [2:0] shamt,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `data` (8-bit): The value to be shifted, treated as a signed two's complement number
- `shamt` (3-bit): Shift amount, range 0 to 7

**Outputs:**
- `result` (8-bit): The arithmetic right-shifted result

The module shifts `data` right by `shamt` positions. The vacated most-significant bits are filled with the original sign bit (data[7]) rather than zeros.

## Examples

- `data = 8'h80` (decimal -128), `shamt = 1`: `result = 8'hC0` (decimal -64)
- `data = 8'h80`, `shamt = 7`: `result = 8'hFF` (decimal -1)
- `data = 8'h7F` (decimal +127), `shamt = 1`: `result = 8'h3F` (decimal +63)
- `data = 8'h7F`, `shamt = 7`: `result = 8'h00` (decimal 0)
- `data = 8'hA5`, `shamt = 4`: `result = 8'hFA`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The arithmetic right shift operator `>>>` in Verilog only behaves as arithmetic shift when applied to a signed type
