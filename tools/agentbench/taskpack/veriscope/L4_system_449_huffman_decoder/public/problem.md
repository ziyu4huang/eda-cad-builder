# Problem 449: Huffman Decoder

**Level**: 4 (System Design)
**Category**: codec

## Description

Design a Huffman decoder that decodes variable-length codes from a serial bitstream using a predefined 8-symbol code table. The decoder processes one bit per clock cycle and outputs decoded symbols.

## Module Interface

```verilog
module huffman_dec(
    input clk,
    input rst,
    input bit_in,
    input bit_valid,
    output reg [7:0] symbol_out,
    output reg symbol_valid
);
```

## Predefined Huffman Code Table

The following code table is used (prefix-free, no code is a prefix of another):

| Symbol | Code    | Length |
|--------|---------|--------|
| 0x41 ('A') | 0       | 1 bit  |
| 0x42 ('B') | 10      | 2 bits |
| 0x43 ('C') | 1100    | 4 bits |
| 0x44 ('D') | 1101    | 4 bits |
| 0x45 ('E') | 1110    | 4 bits |
| 0x46 ('F') | 11110   | 5 bits |
| 0x47 ('G') | 111110  | 6 bits |
| 0x48 ('H') | 111111  | 6 bits |

Bits are consumed MSB first (leftmost bit of the code is received first).

## Specification

### Decoding Process
1. The decoder accepts one bit at a time via `bit_in` when `bit_valid` is high.
2. It accumulates bits and traverses a binary tree to decode symbols.
3. When a complete code is recognized, `symbol_out` is set to the corresponding symbol value and `symbol_valid` is asserted for one cycle.
4. After outputting a symbol, the decoder resets to the root of the tree for the next code.
5. If `bit_valid` is low, the decoder holds its current state (no bit is consumed).

### State Machine
The decoder can be implemented as a state machine that follows the Huffman tree:
- State 0 (Root): bit=0 -> emit 'A' (0x41); bit=1 -> State 1
- State 1: bit=0 -> emit 'B' (0x42); bit=1 -> State 2
- State 2: bit=0 -> State 3; bit=1 -> State 4
- State 3: bit=0 -> emit 'C' (0x43); bit=1 -> emit 'D' (0x44)
- State 4: bit=0 -> emit 'E' (0x45); bit=1 -> State 5
- State 5: bit=0 -> emit 'F' (0x46); bit=1 -> State 6
- State 6: bit=0 -> emit 'G' (0x47); bit=1 -> emit 'H' (0x48)

### Reset Behavior
- On `rst` (synchronous, active-high), the decoder returns to the root state, `symbol_valid` is deasserted, and `symbol_out` is cleared.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `symbol_valid` is asserted for exactly one cycle when a symbol is decoded.
- The decoder can accept the first bit of the next code on the cycle immediately after emitting a symbol.
