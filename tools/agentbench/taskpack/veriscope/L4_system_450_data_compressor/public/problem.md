# Problem 450: Simple LZ77-Style Data Compressor

**Level**: 4 (System Design)
**Category**: compression

## Description

Design a simple LZ77-style data compressor that searches a 16-byte sliding window for matches and emits either literal or match tokens as 16-bit compressed output.

## Module Interface

```verilog
module lz_compress(
    input             clk,
    input             rst,
    input  [7:0]      data_in,       // Input byte
    input             valid_in,      // Input byte valid
    input             start,         // Begin compression (latch length)
    input  [7:0]      length,        // Total number of bytes to compress
    output [15:0]     compressed_out,// Compressed token output
    output            compressed_valid, // Token output valid
    output            done           // Compression complete
);
```

## Specification

### Overview

The compressor receives bytes one at a time (via `data_in`/`valid_in`) and maintains a 16-byte history window. For each incoming byte, it searches the window for the longest match (up to 15 bytes). It emits 16-bit tokens.

### Token Format

Each 16-bit token has one of two formats:

- **Literal token**: `{1'b0, 7'b0000000, data[7:0]}` -- bit[15]=0, bits[14:8]=0, bits[7:0]=literal byte
- **Match token**: `{1'b1, 3'bXXX(unused), offset[3:0], match_length[7:0]}` -- bit[15]=1, bits[14:12]=0, bits[11:8]=offset (1-16 into history, 1=most recent), bits[7:0]=match length (2-15)

### Operation

1. Assert `start` for one cycle. The module latches `length` as the total byte count and begins accepting data.
2. After `start`, feed bytes on `data_in` with `valid_in=1`. The module processes one byte per valid cycle.
3. For each input byte:
   - Search the 16-byte history window for the longest match starting at the current byte. Minimum match length is 2.
   - If a match of length >= 2 is found, buffer subsequent input bytes (consuming them from `valid_in`) until the match is fully consumed, then emit a **match token**.
   - If no match >= 2, emit a **literal token** for the current byte.
4. After each byte is processed (match consumed or literal emitted), shift it into the history window (most recent at position 1).
5. When all `length` bytes have been processed and their tokens emitted, assert `done` for one cycle.

### Simplification

For this simplified version:
- The compressor is **greedy**: it takes the longest match found.
- If multiple positions have the same longest match, prefer the smallest offset (most recent entry).
- Match look-ahead: when a match is found, the compressor must consume the matching bytes from subsequent `valid_in` inputs. During match consumption, no new token is emitted until the full match is consumed.
- Maximum match length is 15 bytes.

### Reset

- Synchronous active-high reset
- All outputs to 0, history window cleared
