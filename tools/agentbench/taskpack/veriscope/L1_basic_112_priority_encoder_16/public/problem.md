# Problem 112: 16-to-4 Priority Encoder

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Design a 16-to-4 priority encoder that outputs the binary-encoded position of the highest-priority (most significant) active input bit.

## Module Interface

```verilog
module priority_encoder_16(
    input [15:0] in,
    output [3:0] out,
    output valid
);
```

## Specification

**Inputs:**
- `in` (16-bit): Input lines, active high

**Outputs:**
- `out` (4-bit): Binary-encoded position of the highest-priority (most significant) set bit
- `valid` (1-bit): High when at least one input bit is active, low when `in == 0`

**Behavior:**
- The encoder scans from bit 15 (highest priority) down to bit 0 (lowest priority).
- `out` reflects the index of the most significant '1' in `in`.
- When `in == 16'b0`, `valid = 0` and `out` is don't-care.

## Examples

| in (hex) | out | valid |
|----------|-----|-------|
| 0x0000   | x   | 0     |
| 0x0001   | 0   | 1     |
| 0x0002   | 1   | 1     |
| 0x8000   | 15  | 1     |
| 0x00FF   | 7   | 1     |
| 0xFFFF   | 15  | 1     |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
