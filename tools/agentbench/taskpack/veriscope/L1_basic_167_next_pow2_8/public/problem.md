# Problem 167: 8-bit Next Power of Two

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that computes the smallest power of two that is greater than or equal to an 8-bit unsigned input value. Since the input can be up to 255, the output may need to be as large as 256, requiring 9 bits for the result.

## Module Interface

```verilog
module next_pow2_8(
    input [7:0] data,
    output [8:0] result
);
```

## Specification

**Inputs:**
- `data` (8-bit): Unsigned input value (0 to 255)

**Outputs:**
- `result` (9-bit): The smallest power of two >= `data`

**Behavior:**
- If `data` is 0, `result` = 1
- If `data` is already a power of two, `result` = `data`
- Otherwise, `result` is the next power of two greater than `data`

## Examples

| data | result | Notes |
|------|--------|-------|
| 0    | 1      | Special case |
| 1    | 1      | 2^0 |
| 2    | 2      | Already a power of two |
| 3    | 4      | Next power of two after 3 |
| 4    | 4      | Already a power of two |
| 5    | 8      | Next power of two after 5 |
| 9    | 16     | Next power of two after 9 |
| 64   | 64     | Already a power of two |
| 65   | 128    | Next power of two after 65 |
| 128  | 128    | Already a power of two |
| 129  | 256    | Next power of two after 129, requires 9 bits |
| 255  | 256    | Next power of two after 255, requires 9 bits |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The output is 9 bits wide to accommodate the case where the result is 256
- A common approach is to use bit manipulation to fill all bits below the highest set bit, then add one
