# Problem 452: SHA-256 Compression Round

**Level**: 4 (System Design)
**Category**: crypto

## Description

Implement one round of the SHA-256 compression function as a purely combinational circuit.

## Module Interface

```verilog
module sha256_round(
    input  [31:0] a_in, b_in, c_in, d_in,
    input  [31:0] e_in, f_in, g_in, h_in,
    input  [31:0] w,    // Message schedule word
    input  [31:0] k,    // Round constant
    output [31:0] a_out, b_out, c_out, d_out,
    output [31:0] e_out, f_out, g_out, h_out
);
```

## Specification

### SHA-256 Round Function

One round of SHA-256 computes:

```
Sigma1(e) = ROTR(e, 6) XOR ROTR(e, 11) XOR ROTR(e, 25)
Ch(e, f, g) = (e AND f) XOR (NOT(e) AND g)
temp1 = h + Sigma1(e) + Ch(e, f, g) + k + w

Sigma0(a) = ROTR(a, 2) XOR ROTR(a, 13) XOR ROTR(a, 22)
Maj(a, b, c) = (a AND b) XOR (a AND c) XOR (b AND c)
temp2 = Sigma0(a) + Maj(a, b, c)

h_out = g_in
g_out = f_in
f_out = e_in
e_out = d_in + temp1
d_out = c_in
c_out = b_in
b_out = a_in
a_out = temp1 + temp2
```

Where `ROTR(x, n)` is a 32-bit right rotation by n positions.

### Notes

- All arithmetic is unsigned 32-bit with natural overflow (modulo 2^32).
- This is a purely combinational module (no clock or reset).
- ROTR(x, n) = (x >> n) | (x << (32 - n))
