# Problem 344: Single Error Correction Hamming(12,8)

**Level**: 3 (Module Design)
**Category**: coding

## Description

Design a combinational Hamming(12,8) encoder and decoder that provides Single Error Correction (SEC). The module has separate encode and decode paths that operate independently.

## Module Interface

```verilog
module sec_hamming_12_8(
    input  [7:0]  data_in,
    output [11:0] encoded,
    input  [11:0] encoded_in,
    output [7:0]  decoded,
    output        error_detected,
    output        error_corrected
);
```

## Specification

### Bit Position Mapping

The 12-bit encoded word uses positions 1-12. Parity bits are at positions that are powers of 2 (1, 2, 4, 8). Data bits fill the remaining positions:

| Position | 1  | 2  | 3  | 4  | 5  | 6  | 7  | 8  | 9  | 10 | 11 | 12 |
|----------|----|----|----|----|----|----|----|----|----|----|----|----|
| Content  | P1 | P2 | D1 | P4 | D2 | D3 | D4 | P8 | D5 | D6 | D7 | D8 |

In the 12-bit vector `encoded[11:0]`:
- `encoded[0]` = P1 (position 1)
- `encoded[1]` = P2 (position 2)
- `encoded[2]` = D1 = data_in[0] (position 3)
- `encoded[3]` = P4 (position 4)
- `encoded[4]` = D2 = data_in[1] (position 5)
- `encoded[5]` = D3 = data_in[2] (position 6)
- `encoded[6]` = D4 = data_in[3] (position 7)
- `encoded[7]` = P8 (position 8)
- `encoded[8]` = D5 = data_in[4] (position 9)
- `encoded[9]` = D6 = data_in[5] (position 10)
- `encoded[10]` = D7 = data_in[6] (position 11)
- `encoded[11]` = D8 = data_in[7] (position 12)

### Encoder

Compute parity bits using even parity:
- **P1** (position 1): covers positions with bit 0 set in their position number: 1,3,5,7,9,11 -> P1,D1,D2,D4,D5,D7
- **P2** (position 2): covers positions with bit 1 set: 2,3,6,7,10,11 -> P2,D1,D3,D4,D6,D7
- **P4** (position 4): covers positions with bit 2 set: 4,5,6,7,12 -> P4,D2,D3,D4,D8
- **P8** (position 8): covers positions with bit 3 set: 8,9,10,11,12 -> P8,D5,D6,D7,D8

Each parity bit is set so that the XOR of all bits in its group (including the parity bit itself) is 0 (even parity).

### Decoder

1. Compute syndrome bits S1, S2, S4, S8 by checking parity of each group in `encoded_in`:
   - S1 = XOR of positions 1,3,5,7,9,11
   - S2 = XOR of positions 2,3,6,7,10,11
   - S4 = XOR of positions 4,5,6,7,12
   - S8 = XOR of positions 8,9,10,11,12

2. The syndrome `{S8, S4, S2, S1}` gives the error position (1-12). If syndrome is 0, no error.

3. If syndrome is non-zero, flip the bit at the indicated position to correct it.

4. Extract the 8 data bits from the (possibly corrected) 12-bit word.

5. **error_detected**: 1 if syndrome is non-zero.
6. **error_corrected**: 1 if syndrome is non-zero (single-bit error is always correctable in SEC).

### Notes

- The encoder and decoder paths are independent combinational circuits.
- `data_in` feeds the encoder. `encoded_in` feeds the decoder.
- All operations are purely combinational.

## Timing

- All operations are purely combinational.
