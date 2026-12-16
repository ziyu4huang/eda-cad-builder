# Problem 285: 16-bit Barrel Shifter

**Level**: 3 (Module Design)
**Category**: alu

## Description

Design a combinational 16-bit barrel shifter that supports left shift, right logical shift, and right arithmetic shift.

## Module Interface

```verilog
module barrel_shifter_16(
    input  [15:0] data,
    input  [3:0]  shamt,
    input         dir,
    input         arith,
    output [15:0] result
);
```

## Specification

- **`dir`**: Shift direction. `0` = left, `1` = right.
- **`arith`**: Shift type. `0` = logical (fill with zeros), `1` = arithmetic.
- **`shamt`**: Shift amount, 0 to 15.

### Shift Modes:

| dir | arith | Operation                  | Fill bits          |
|-----|-------|----------------------------|--------------------|
|  0  |   0   | Logical left shift         | Zeros from right   |
|  0  |   1   | Logical left shift         | Zeros from right (same as logical left) |
|  1  |   0   | Logical right shift        | Zeros from left    |
|  1  |   1   | Arithmetic right shift     | Sign bit (data[15]) from left |

- Arithmetic left shift is the same as logical left shift (fill with zeros).
- Arithmetic right shift fills vacated MSBs with the sign bit (`data[15]`).
- When `shamt` is 0, `result` = `data` regardless of other controls.
- This is a purely **combinational** design (no clock input).
