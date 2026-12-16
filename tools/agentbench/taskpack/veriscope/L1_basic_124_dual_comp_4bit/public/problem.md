# Problem 124: Dual 4-bit Comparator

## Description

Implement two independent 4-bit unsigned magnitude comparators in a single module. One comparator compares inputs `a` and `b`, and the other compares inputs `c` and `d`. Each comparator produces three mutually exclusive outputs: greater-than, equal, and less-than.

## Module Interface

```verilog
module dual_comp_4bit(
    input [3:0] a,
    input [3:0] b,
    input [3:0] c,
    input [3:0] d,
    output ab_gt,
    output ab_eq,
    output ab_lt,
    output cd_gt,
    output cd_eq,
    output cd_lt
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `a` (4-bit): First operand for comparator 1
- `b` (4-bit): Second operand for comparator 1
- `c` (4-bit): First operand for comparator 2
- `d` (4-bit): Second operand for comparator 2

**Outputs:**
- `ab_gt` (1-bit): 1 if a > b (unsigned), 0 otherwise
- `ab_eq` (1-bit): 1 if a == b, 0 otherwise
- `ab_lt` (1-bit): 1 if a < b (unsigned), 0 otherwise
- `cd_gt` (1-bit): 1 if c > d (unsigned), 0 otherwise
- `cd_eq` (1-bit): 1 if c == d, 0 otherwise
- `cd_lt` (1-bit): 1 if c < d (unsigned), 0 otherwise

**Operation:**
- For each comparator, exactly one of the three outputs (gt, eq, lt) should be 1 at any time
- Comparisons are unsigned (values range from 0 to 15)
- The two comparators operate independently

## Examples

| a  | b  | ab_gt | ab_eq | ab_lt | c  | d  | cd_gt | cd_eq | cd_lt |
|----|----| ------|-------|-------|----|----|-------|-------|-------|
| 5  | 3  | 1     | 0     | 0     | 7  | 7  | 0     | 1     | 0     |
| 0  | 0  | 0     | 1     | 0     | 0  | 15 | 0     | 0     | 1     |
| 15 | 0  | 1     | 0     | 0     | 0  | 15 | 0     | 0     | 1     |

## Notes

- This is a purely combinational circuit
- Both comparators must function independently
- Unsigned comparison: treat all 4-bit values as non-negative integers 0 through 15
