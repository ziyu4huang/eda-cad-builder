# Problem 300: Hamming(7,4) Decoder with Error Correction

**Level**: 3 (Module Design)
**Category**: encoding

## Description

Design a combinational Hamming(7,4) decoder that detects and corrects single-bit errors in a 7-bit received codeword and extracts the 4 data bits.

## Module Interface

```verilog
module hamming_7_4_dec(
    input [6:0] received,
    output [3:0] data,
    output error_detected,
    output error_corrected
);
```

## Specification

The 7-bit received codeword uses the following bit position mapping (1-indexed positions):

| Position | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|----------|---|---|---|---|---|---|---|
| Bit      | p1| p2| d1| p4| d2| d3| d4|
| received |[0]|[1]|[2]|[3]|[4]|[5]|[6]|

### Syndrome Computation

Compute the 3-bit syndrome:
- `s1 = received[0] XOR received[2] XOR received[4] XOR received[6]` (positions 1,3,5,7)
- `s2 = received[1] XOR received[2] XOR received[5] XOR received[6]` (positions 2,3,6,7)
- `s4 = received[3] XOR received[4] XOR received[5] XOR received[6]` (positions 4,5,6,7)
- `syndrome = {s4, s2, s1}` (3-bit value)

### Error Detection and Correction

- If `syndrome == 0`: No error. `error_detected = 0`, `error_corrected = 0`.
- If `syndrome != 0`: Single-bit error at position `syndrome` (1-indexed). Flip the bit at position `syndrome - 1` (0-indexed) in the received word to correct it. `error_detected = 1`, `error_corrected = 1`.

### Data Extraction

After correction, extract data bits from the corrected codeword:
- `data[0] = corrected[2]` (d1, position 3)
- `data[1] = corrected[4]` (d2, position 5)
- `data[2] = corrected[5]` (d3, position 6)
- `data[3] = corrected[6]` (d4, position 7)

## Design Notes

- This is a purely combinational circuit (no clock or reset).
- The decoder can correct any single-bit error in the 7-bit codeword.
