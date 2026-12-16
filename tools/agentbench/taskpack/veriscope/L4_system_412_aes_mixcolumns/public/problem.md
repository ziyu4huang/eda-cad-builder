# Problem 412: AES MixColumns

**Level**: 4 (System Design)
**Category**: system

## Description

Design a combinational module implementing the AES MixColumns transformation on a single column (4 bytes). This operation uses Galois Field GF(2^8) arithmetic with the irreducible polynomial x^8 + x^4 + x^3 + x + 1 (0x11B).

## Module Interface

```verilog
module aes_mixcolumns(
    input [31:0] col_in,
    output [31:0] col_out
);
```

## Specification

The input `col_in[31:0]` represents four bytes of one AES state column:
- `col_in[31:24]` = s0 (top byte)
- `col_in[23:16]` = s1
- `col_in[15:8]`  = s2
- `col_in[7:0]`   = s3 (bottom byte)

The MixColumns operation multiplies the column by a fixed matrix in GF(2^8):

```
| r0 |   | 2  3  1  1 |   | s0 |
| r1 | = | 1  2  3  1 | * | s1 |
| r2 |   | 1  1  2  3 |   | s2 |
| r3 |   | 3  1  1  2 |   | s3 |
```

Where multiplication and addition are in GF(2^8):
- Addition in GF(2^8) is XOR.
- Multiplication by 1: identity.
- Multiplication by 2 (xtime): left shift by 1, then XOR with 0x1B if the MSB was set.
- Multiplication by 3: xtime(a) XOR a.

The output is:
```
r0 = (2*s0) ^ (3*s1) ^ s2 ^ s3
r1 = s0 ^ (2*s1) ^ (3*s2) ^ s3
r2 = s0 ^ s1 ^ (2*s2) ^ (3*s3)
r3 = (3*s0) ^ s1 ^ s2 ^ (2*s3)
```

`col_out = {r0, r1, r2, r3}`

## Timing

- This is a purely combinational module (no clock).
