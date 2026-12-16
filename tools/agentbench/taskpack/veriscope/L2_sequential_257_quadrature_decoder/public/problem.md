# Rotation Detector (Quadrature Decoder)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Problem Description

Design a quadrature encoder decoder. The module tracks two quadrature signals (A and B) to determine rotation direction and maintain a position count.

### Quadrature Encoding:
- Clockwise (CW) sequence: AB = 00 -> 01 -> 11 -> 10 -> 00 (A leads B)
- Counter-clockwise (CCW) sequence: AB = 00 -> 10 -> 11 -> 01 -> 00 (B leads A)

### Behavior:
- On each valid CW transition, increment count by 1 and set direction=0.
- On each valid CCW transition, decrement count by 1 and set direction=1.
- count is an 8-bit signed position counter (wraps on overflow/underflow).
- direction output: 0 = CW (last movement was clockwise), 1 = CCW (last movement was counter-clockwise).
- On reset, count=0 and direction=0.

### Valid transitions (based on {prev_a, prev_b} -> {a, b}):
- CW: 00->01, 01->11, 11->10, 10->00
- CCW: 00->10, 10->11, 11->01, 01->00

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
