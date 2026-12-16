# Problem 299: Hamming(7,4) Encoder

**Level**: 3 (Module Design)
**Category**: encoding

## Description

Design a combinational Hamming(7,4) encoder that takes 4 data bits and produces a 7-bit codeword with 3 parity bits for single-bit error correction.

## Module Interface

```verilog
module hamming_7_4_enc(
    input [3:0] data,
    output [6:0] encoded
);
```

## Specification

The 7-bit encoded output uses the following bit position mapping (1-indexed positions):

| Position | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|----------|---|---|---|---|---|---|---|
| Bit      | p1| p2| d1| p4| d2| d3| d4|
| encoded  |[0]|[1]|[2]|[3]|[4]|[5]|[6]|

Where:
- `d1 = data[0]`, `d2 = data[1]`, `d3 = data[2]`, `d4 = data[3]`
- `p1 = encoded[0]` (parity for positions 1,3,5,7)
- `p2 = encoded[1]` (parity for positions 2,3,6,7)
- `p4 = encoded[3]` (parity for positions 4,5,6,7)

Parity equations (even parity):
- `p1 = d1 XOR d2 XOR d4` = `data[0] XOR data[1] XOR data[3]`
- `p2 = d1 XOR d3 XOR d4` = `data[0] XOR data[2] XOR data[3]`
- `p4 = d2 XOR d3 XOR d4` = `data[1] XOR data[2] XOR data[3]`

## Design Notes

- This is a purely combinational circuit (no clock or reset).
- The output should be valid as soon as the input changes (combinational delay only).
