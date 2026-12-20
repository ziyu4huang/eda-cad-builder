# Problem 135: 4-bit Magnitude Comparator with Enable

**Level**: 1 (Basic Combinational Logic)
**Category**: comparators

## Description

Implement a 4-bit unsigned magnitude comparator with an enable input. When enabled, the circuit compares two 4-bit unsigned values and indicates their relative magnitude. When disabled, all outputs are forced to zero.

## Module Interface

```verilog
module mag_comp_4bit_en(
    input [3:0] a,
    input [3:0] b,
    input enable,
    output gt,
    output eq,
    output lt
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `a` (4-bit): First unsigned value
- `b` (4-bit): Second unsigned value
- `enable` (1-bit): Enable control

**Outputs:**
- `gt` (1-bit): Asserted when `a > b` (unsigned) and enabled
- `eq` (1-bit): Asserted when `a == b` and enabled
- `lt` (1-bit): Asserted when `a < b` (unsigned) and enabled

When `enable = 1`:
- Exactly one of `gt`, `eq`, `lt` is asserted at any time
- `gt = 1` if `a > b`
- `eq = 1` if `a == b`
- `lt = 1` if `a < b`

When `enable = 0`:
- `gt = 0`, `eq = 0`, `lt = 0`

## Examples

- `a=5, b=3, enable=1`: `gt=1, eq=0, lt=0`
- `a=3, b=5, enable=1`: `gt=0, eq=0, lt=1`
- `a=7, b=7, enable=1`: `gt=0, eq=1, lt=0`
- `a=5, b=3, enable=0`: `gt=0, eq=0, lt=0`

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Comparison is unsigned
