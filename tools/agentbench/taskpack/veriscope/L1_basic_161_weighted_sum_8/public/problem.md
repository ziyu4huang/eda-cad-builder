# Problem 161: 8-bit Weighted Sum

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Design a combinational circuit that computes the weighted sum of three 8-bit unsigned inputs. The formula is: result = 2*a + 3*b + c. The output must be 16 bits wide to hold the maximum possible result (2*255 + 3*255 + 255 = 1530).

## Module Interface

```verilog
module weighted_sum_8(
    input [7:0] a,
    input [7:0] b,
    input [7:0] c,
    output [15:0] result
);
```

## Specification

**Inputs:**
- `a` (8-bit): First unsigned operand (0 to 255)
- `b` (8-bit): Second unsigned operand (0 to 255)
- `c` (8-bit): Third unsigned operand (0 to 255)

**Outputs:**
- `result` (16-bit): The weighted sum 2*a + 3*b + c

**Behavior:**
- Compute `result = 2*a + 3*b + c`
- The maximum result is 2*255 + 3*255 + 255 = 1530, which fits in 16 bits

## Examples

| a   | b   | c   | result | Notes                          |
|-----|-----|-----|--------|--------------------------------|
| 0   | 0   | 0   | 0      | All zeros                      |
| 1   | 1   | 1   | 6      | 2+3+1                          |
| 255 | 255 | 255 | 1530   | Maximum: 510+765+255           |
| 100 | 0   | 0   | 200    | Only a contributes             |
| 0   | 100 | 0   | 300    | Only b contributes             |
| 0   | 0   | 100 | 100    | Only c contributes             |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Weighted sums are fundamental in digital signal processing and neural network hardware
