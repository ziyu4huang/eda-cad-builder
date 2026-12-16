# Problem 323: Simplified Reed-Solomon Encoder GF(2^4)

**Level**: 3 (Module Design)
**Category**: encoding

## Description

Design a simplified Reed-Solomon encoder operating over GF(2^4). The encoder takes 4 data symbols (each 4 bits) and produces 2 parity symbols, creating a (6,4) RS code.

## Module Interface

```verilog
module rs_encoder_4_2(
    input clk,
    input rst,
    input [3:0] data_in,
    input data_valid,
    output reg [3:0] parity_out,
    output reg parity_valid,
    output reg busy
);
```

## Specification

### GF(2^4) Arithmetic
- The field is GF(2^4) with the irreducible polynomial P(x) = x^4 + x + 1 (binary: 10011).
- Addition in GF(2^4) is XOR.
- Multiplication in GF(2^4) uses polynomial multiplication modulo P(x).

### Generator Polynomial
- The generator polynomial for 2 parity symbols is: g(x) = (x - alpha)(x - alpha^2), where alpha is a primitive element of GF(2^4).
- With alpha = 2 (binary 0010): g(x) = x^2 + (alpha^2 + alpha)*x + alpha^3 = x^2 + 6*x + 8 (in GF(2^4) decimal notation).
- In other words, g(x) = x^2 + 4'b0110*x + 4'b1000. (Note: alpha=2, alpha^2=4, alpha+alpha^2=6, alpha^3=8.)

### Encoding Process
- The encoder uses an LFSR-based systematic encoding approach.
- Data symbols are fed in one per clock cycle (MSB symbol first, i.e., d3, d2, d1, d0).
- After 4 data symbols are fed, the LFSR holds the 2 parity symbols.
- The encoder outputs parity symbols one per clock cycle (high-order parity first).

### Protocol
1. Initially, `busy` = 0 and `parity_valid` = 0.
2. When `data_valid` is asserted with `busy` = 0, the encoder starts accepting data. `busy` goes high on the next clock.
3. The encoder accepts exactly 4 consecutive data symbols (data_valid must remain high for 4 consecutive cycles once started).
4. After accepting 4 symbols, the encoder outputs 2 parity symbols on consecutive cycles with `parity_valid` = 1.
5. After outputting both parity symbols, `busy` returns to 0.

### LFSR Encoding Detail
- Two registers r0, r1 (each 4 bits), initialized to 0.
- For each data symbol d_i (i = 3 down to 0):
  - feedback = d_i XOR r1
  - r1 = r0 XOR gf_mult(feedback, g1)   (g1 = 4'b0110)
  - r0 = gf_mult(feedback, g0)           (g0 = 4'b1000)
- After 4 symbols: parity1 = r1 (output first), parity0 = r0 (output second).

### Reset
- Synchronous active-high reset clears all registers and outputs.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high.
