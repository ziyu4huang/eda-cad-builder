# Problem 159: 8-bit Conditional Swap

**Level**: 1 (Basic Combinational Logic)
**Category**: data_conversion

## Description

Design a combinational circuit that conditionally swaps two 8-bit values. When the swap control signal is low, the inputs pass through unchanged. When the swap signal is high, the two outputs are exchanged.

## Module Interface

```verilog
module cond_swap_8(
    input [7:0] a,
    input [7:0] b,
    input swap,
    output [7:0] out_a,
    output [7:0] out_b
);
```

## Specification

**Inputs:**
- `a` (8-bit): First input value
- `b` (8-bit): Second input value
- `swap` (1-bit): Swap control signal

**Outputs:**
- `out_a` (8-bit): First output value
- `out_b` (8-bit): Second output value

**Behavior:**
- When `swap = 0`: `out_a = a`, `out_b = b` (pass-through)
- When `swap = 1`: `out_a = b`, `out_b = a` (swapped)

## Examples

| a    | b    | swap | out_a | out_b |
|------|------|------|-------|-------|
| 0x12 | 0x34 | 0    | 0x12  | 0x34  |
| 0x12 | 0x34 | 1    | 0x34  | 0x12  |
| 0xAA | 0xAA | 1    | 0xAA  | 0xAA  |
| 0xFF | 0x00 | 1    | 0x00  | 0xFF  |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Conditional swap is a fundamental building block in sorting networks and data routing
