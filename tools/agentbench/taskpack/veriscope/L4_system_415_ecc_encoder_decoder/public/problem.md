# Problem 415: BCH(15,7) Encoder/Decoder

**Level**: 4 (System Design)
**Category**: system

## Description

Design a BCH(15,7) encoder and decoder. The encoder takes 7-bit data and produces a 15-bit codeword. The decoder can correct up to 2 bit errors in a received 15-bit codeword.

## Module Interface

```verilog
module bch_15_7(
    input clk,
    input rst,
    input [6:0] encode_data,
    input encode_en,
    output reg [14:0] codeword_out,
    input [14:0] decode_in,
    input decode_en,
    output reg [6:0] decoded_data,
    output reg decode_valid,
    output reg [1:0] error_count
);
```

## Specification

### BCH(15,7) Code Parameters
- Code length n = 15
- Data bits k = 7
- Parity bits: 8
- Error correction capability t = 2 (corrects up to 2 errors)
- Generator polynomial: g(x) = x^8 + x^7 + x^6 + x^4 + 1 (binary: 111010001 = 0x1D1)

### Encoding (systematic form)
- The 7 data bits occupy the high-order positions [14:8] of the 15-bit codeword.
- The 8 parity bits are the remainder of dividing x^8 * data(x) by g(x), placed in positions [7:0].
- When `encode_en` is asserted, `codeword_out` is produced on the next clock edge.

### Decoding
- When `decode_en` is asserted, the module computes the syndrome by dividing the received 15-bit word by g(x).
- If syndrome is 0: no errors, `error_count=0`.
- If syndrome matches a single-bit error pattern: correct 1 bit, `error_count=1`.
- If syndrome matches a 2-bit error pattern: correct 2 bits, `error_count=2`.
- If the error pattern cannot be decoded (>2 errors): `error_count=3` (uncorrectable), output the uncorrected data bits.
- `decoded_data` = corrected bits [14:8] of the codeword.
- `decode_valid` is asserted for one cycle when decoding completes.
- Decoding takes 1 clock cycle (results on next edge after `decode_en`).

### Syndrome-based Decoding
The syndrome is computed as the remainder of r(x) / g(x). Error correction uses a syndrome lookup table:
- Syndrome = 0: no error
- For each single-bit position i (0..14): the syndrome is x^i mod g(x). If the computed syndrome matches, flip bit i.
- For each pair of positions (i,j): the syndrome is (x^i + x^j) mod g(x). If matched, flip bits i and j.

### Reset
- On reset, all outputs are cleared.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
- Encoding latency: 1 clock cycle.
- Decoding latency: 1 clock cycle.
