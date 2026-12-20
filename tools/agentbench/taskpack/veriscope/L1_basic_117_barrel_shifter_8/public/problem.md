# Problem 117: 8-bit Barrel Shifter

**Level**: 1 (Basic Combinational Logic)
**Category**: shifters

## Description

Implement an 8-bit barrel shifter that can perform logical left or right shifts by a variable amount (0 to 7 positions). Vacated bit positions are filled with zeros.

## Module Interface

```verilog
module barrel_shifter_8(
    input [7:0] data,
    input [2:0] shamt,
    input dir,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `data` (8-bit): The input data to be shifted
- `shamt` (3-bit): Shift amount, 0 to 7
- `dir` (1-bit): Shift direction. 0 = left shift, 1 = right shift

**Outputs:**
- `result` (8-bit): The shifted result

This is a logical (not arithmetic) shifter. Vacated positions are always filled with zeros regardless of the shift direction.

## Examples

- `data = 8'hFF, shamt = 0, dir = 0`: No shift, `result = 8'hFF`
- `data = 8'hFF, shamt = 1, dir = 0`: Left shift by 1, `result = 8'hFE`
- `data = 8'hFF, shamt = 1, dir = 1`: Right shift by 1, `result = 8'h7F`
- `data = 8'h01, shamt = 3, dir = 0`: Left shift by 3, `result = 8'h08`
- `data = 8'h80, shamt = 7, dir = 1`: Right shift by 7, `result = 8'h01`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
