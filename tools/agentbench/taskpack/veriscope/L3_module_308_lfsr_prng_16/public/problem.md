# Problem 308: 16-bit LFSR Pseudo-Random Number Generator

**Level**: 3 (Module Design)
**Category**: lfsr

## Description

Design a 16-bit Fibonacci LFSR (Linear Feedback Shift Register) pseudo-random number generator. The LFSR uses taps at bit positions 16, 15, 13, and 4 (1-indexed) to generate a maximal-length sequence.

## Module Interface

```verilog
module lfsr_prng_16(
    input clk,
    input rst,
    input [15:0] seed,
    input load_seed,
    output [15:0] rand_out
);
```

## Specification

- On synchronous reset (`rst` high), the LFSR register is loaded with `16'hACE1` (a non-zero default seed).
- When `load_seed` is asserted (and `rst` is not), the LFSR register is loaded with the value on `seed`. If `seed` is zero, load `16'hACE1` instead (LFSR must never be all zeros).
- On each clock cycle (when neither `rst` nor `load_seed` is active), the LFSR shifts left by one bit. The new bit 0 is the XOR of bits 15, 14, 12, and 3 (0-indexed), corresponding to polynomial taps x^16 + x^15 + x^13 + x^4 + 1.
- `rand_out` reflects the current LFSR register value at all times.

### Feedback polynomial

The feedback bit is: `lfsr[15] ^ lfsr[14] ^ lfsr[12] ^ lfsr[3]`

The shift operation is: `lfsr <= {lfsr[14:0], feedback_bit}`

## Design Notes

- The LFSR must never enter the all-zeros state.
- All operations are synchronous to the rising edge of `clk`.
