# Problem 154: 8-bit Clamp (Min/Max Bound)

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Implement an 8-bit unsigned clamping circuit that constrains a value to lie within a specified range [min_val, max_val].

## Module Interface

```verilog
module clamp_8bit(
    input [7:0] value,
    input [7:0] min_val,
    input [7:0] max_val,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `value` (8-bit unsigned): The input value to be clamped
- `min_val` (8-bit unsigned): The lower bound of the range
- `max_val` (8-bit unsigned): The upper bound of the range

**Outputs:**
- `result` (8-bit unsigned): The clamped output value

The clamping logic is:
- If `value < min_val`, then `result = min_val`
- If `value > max_val`, then `result = max_val`
- Otherwise, `result = value`

You may assume that `min_val <= max_val` in all test cases.

## Examples

- `value=100, min_val=50, max_val=200`: `result=100` (in range)
- `value=10, min_val=50, max_val=200`: `result=50` (below min)
- `value=250, min_val=50, max_val=200`: `result=200` (above max)
- `value=50, min_val=50, max_val=50`: `result=50` (min == max)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- All comparisons are unsigned
