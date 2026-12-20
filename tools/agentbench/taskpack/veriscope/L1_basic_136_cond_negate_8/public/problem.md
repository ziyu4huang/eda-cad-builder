# Problem 136: 8-bit Conditional Negate

**Level**: 1 (Basic Combinational Logic)
**Category**: arithmetic

## Description

Implement an 8-bit conditional negation circuit. When the control signal is asserted, the output is the two's complement negation of the input. Otherwise, the input passes through unchanged.

## Module Interface

```verilog
module cond_negate_8(
    input [7:0] in_val,
    input negate,
    output [7:0] out_val
);
```

## Specification

**Inputs:**
- `in_val` (8-bit): The input value (treated as unsigned)
- `negate` (1-bit): Control signal. 0 = pass-through, 1 = negate

**Outputs:**
- `out_val` (8-bit): The result, either `in_val` or `-in_val` (two's complement)

When `negate = 0`, the output equals the input directly. When `negate = 1`, the output is the two's complement negation of the input, computed as `~in_val + 1`. The operation is performed on the 8-bit unsigned value, and the result wraps within 8 bits.

## Examples

- `in_val = 8'd0, negate = 0`: `out_val = 8'd0`
- `in_val = 8'd1, negate = 0`: `out_val = 8'd1`
- `in_val = 8'd1, negate = 1`: `out_val = 8'd255` (since -1 in 8-bit two's complement is 255)
- `in_val = 8'd127, negate = 1`: `out_val = 8'd129`
- `in_val = 8'd128, negate = 1`: `out_val = 8'd128` (special case: -128 wraps to 128)
- `in_val = 8'd0, negate = 1`: `out_val = 8'd0` (negation of zero is zero)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
