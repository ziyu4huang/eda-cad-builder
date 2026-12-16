# Problem 237: 16-bit Linear Feedback Shift Register

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Description

Design a 16-bit Linear Feedback Shift Register (LFSR) with taps at bit positions 15, 14, 12, and 3 (XOR feedback). The LFSR generates a maximum-length pseudo-random sequence of 2^16 - 1 = 65535 states before repeating.

## Module Interface

```verilog
module lfsr16_maxlen(
    input clk, input rst,
    output [15:0] q
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)

**Outputs:**
- `q[15:0]`: 16-bit current LFSR state

**Behavior:**
- On `posedge clk`:
  - If `rst`: q <= 16'h0001 (seed value, must be non-zero).
  - Else: shift left by 1 bit. The new LSB (bit 0) is the feedback, computed as XOR of the old bits 15, 14, 12, and 3.
- The feedback polynomial corresponds to tapping bit positions 15, 14, 12, 3 (0-indexed from LSB) of the current state.
- The LFSR should produce a non-repeating sequence for 65535 cycles.

**Feedback computation:**
```
feedback = q[15] ^ q[14] ^ q[12] ^ q[3]
q_next = {q[14:0], feedback}
```

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The seed (reset) value must be non-zero; zero is the lock-up state for an LFSR
- This LFSR type is known as a Galois/Fibonacci LFSR (external XOR)
- Follow standard synchronous design practices
