# Problem 312: 8-bit Ones-Complement Checksum Accumulator

**Level**: 3 (Module Design)
**Category**: checksum

## Description

Design an 8-bit checksum accumulator that computes a running ones-complement sum of incoming data bytes. This is similar to the Internet checksum algorithm but operating on 8-bit values.

## Module Interface

```verilog
module checksum_8(
    input clk,
    input rst,
    input [7:0] data_in,
    input valid,
    output [7:0] checksum
);
```

## Specification

- On synchronous reset (`rst` high), the internal accumulator is cleared to `8'h00`.
- When `valid` is asserted, `data_in` is added to the accumulator using ones-complement addition:
  1. Compute a 9-bit sum: `sum = accumulator + data_in`
  2. If there is a carry out (bit 8 of the sum is 1), add the carry back: `result = sum[7:0] + 1`
  3. Store the result back in the accumulator.
- When `valid` is not asserted, the accumulator holds its value.
- The `checksum` output is the bitwise complement (ones-complement) of the current accumulator value. That is, `checksum = ~accumulator`.

### Ones-complement Addition

Ones-complement addition wraps the carry bit around. For example:
- `0xFF + 0x01`: binary sum = `0x100`, carry = 1, result = `0x00 + 0x01 = 0x01`
- `0x80 + 0x80`: binary sum = `0x100`, carry = 1, result = `0x00 + 0x01 = 0x01`
- `0x45 + 0x23`: binary sum = `0x068`, carry = 0, result = `0x68`

## Design Notes

- All operations are synchronous to the rising edge of `clk`.
- The output `checksum` is the complement of the accumulator, suitable for verification (appending checksum to data should yield zero on re-computation).
