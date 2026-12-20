# Problem 137: 8-bit Maximum of Four

**Level**: 1 (Basic Combinational Logic)
**Category**: comparators

## Description

Implement a circuit that finds the maximum value among four 8-bit unsigned inputs.

## Module Interface

```verilog
module max_of_four(
    input [7:0] a,
    input [7:0] b,
    input [7:0] c,
    input [7:0] d,
    output [7:0] max_val
);
```

## Specification

**Inputs:**
- `a` (8-bit): First unsigned input value
- `b` (8-bit): Second unsigned input value
- `c` (8-bit): Third unsigned input value
- `d` (8-bit): Fourth unsigned input value

**Outputs:**
- `max_val` (8-bit): The maximum value among `a`, `b`, `c`, and `d`

All comparisons are unsigned. The output should equal the largest of the four input values.

## Examples

- `a=10, b=20, c=30, d=40`: `max_val = 40`
- `a=255, b=0, c=0, d=0`: `max_val = 255`
- `a=50, b=50, c=50, d=50`: `max_val = 50`
- `a=100, b=200, c=150, d=175`: `max_val = 200`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
