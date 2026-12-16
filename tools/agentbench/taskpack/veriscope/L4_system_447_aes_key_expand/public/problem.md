# Problem 447: AES-128 Key Expansion

**Level**: 4 (System Design)
**Category**: cryptography

## Description

Design an AES-128 key expansion module that generates 11 round keys (round 0 through round 10) from an initial 128-bit cipher key. The module produces one round key per clock cycle after being started.

## Module Interface

```verilog
module aes_key_expand(
    input clk,
    input rst,
    input [127:0] key_in,
    input start,
    output reg [127:0] round_key,
    output reg [3:0] round_num,
    output reg key_valid,
    output reg done
);
```

## Specification

### AES-128 Key Schedule Algorithm
The initial key is divided into 4 words (W[0]..W[3]), each 32 bits. For each subsequent round i (1 to 10), four new words are generated:

```
W[4i]   = W[4(i-1)] XOR SubWord(RotWord(W[4i-1])) XOR Rcon[i]
W[4i+1] = W[4(i-1)+1] XOR W[4i]
W[4i+2] = W[4(i-1)+2] XOR W[4i+1]
W[4i+3] = W[4(i-1)+3] XOR W[4i+2]
```

Where:
- **RotWord**: Rotates a 32-bit word left by 8 bits: {b0,b1,b2,b3} -> {b1,b2,b3,b0}
- **SubWord**: Applies the AES S-box substitution to each byte of the word
- **Rcon**: Round constants: Rcon[1]=0x01, Rcon[2]=0x02, Rcon[3]=0x04, Rcon[4]=0x08, Rcon[5]=0x10, Rcon[6]=0x20, Rcon[7]=0x40, Rcon[8]=0x80, Rcon[9]=0x1B, Rcon[10]=0x36

### AES S-Box
The S-box lookup table must be implemented (can be a case statement or lookup ROM). The standard AES S-box mapping is used.

### Operation
1. When `start` is asserted, the module captures `key_in` and begins expansion.
2. On the first cycle after start, `round_key` = `key_in` (round 0), `round_num` = 0, `key_valid` = 1.
3. On each subsequent cycle, the next round key is generated and output with incrementing `round_num`.
4. After round 10 is output, `done` is asserted for one cycle.
5. The module ignores `start` while expansion is in progress.

### Reset Behavior
- On `rst` (synchronous, active-high), all outputs are cleared, the state machine returns to idle.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- One round key is produced per clock cycle (11 cycles total for complete expansion).
