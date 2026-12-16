# Problem 408: XTEA Encryption Engine

**Level**: 4 (System Design)
**Category**: crypto

## Description

Design a XTEA (eXtended Tiny Encryption Algorithm) engine that performs encryption and decryption on 64-bit data blocks using a 128-bit key. The engine performs 32 rounds iteratively (one round per clock cycle).

## Module Interface

```verilog
module xtea_engine(
    input             clk,
    input             rst,
    input             start,     // begin operation
    input             encrypt,   // 1=encrypt, 0=decrypt
    input  [127:0]    key,       // 128-bit key (4 x 32-bit words)
    input  [63:0]     data_in,   // 64-bit input block
    output [63:0]     data_out,  // 64-bit output block
    output            done       // operation complete pulse
);
```

## Specification

### XTEA Algorithm

The XTEA algorithm operates on two 32-bit halves (v0, v1) of a 64-bit block using a 128-bit key split into four 32-bit words (key[0], key[1], key[2], key[3]).

**Encryption (32 rounds):**
```
sum = 0
delta = 32'h9E3779B9
for i = 0 to 31:
    v0 = v0 + ((((v1 << 4) ^ (v1 >> 5)) + v1) ^ (sum + key[sum & 3]))
    sum = sum + delta
    v1 = v1 + ((((v0 << 4) ^ (v0 >> 5)) + v0) ^ (sum + key[(sum >> 11) & 3]))
```

**Decryption (32 rounds):**
```
sum = delta * 32 = 32'hC6EF3720
delta = 32'h9E3779B9
for i = 0 to 31:
    v1 = v1 - ((((v0 << 4) ^ (v0 >> 5)) + v0) ^ (sum + key[(sum >> 11) & 3]))
    sum = sum - delta
    v0 = v0 - ((((v1 << 4) ^ (v1 >> 5)) + v1) ^ (sum + key[sum & 3]))
```

### Key Indexing
- key[0] = key[31:0]
- key[1] = key[63:32]
- key[2] = key[95:64]
- key[3] = key[127:96]

### Data Mapping
- v0 = data_in[31:0]
- v1 = data_in[63:32]
- data_out = {v1_final, v0_final}

### Operation
1. When `start` is asserted, latch inputs and begin processing
2. Perform one round per clock cycle (32 cycles total)
3. Each round computes both the v0 and v1 updates
4. After 32 rounds, assert `done` for one cycle and present result on `data_out`
5. `data_out` holds its value until next operation completes

### Reset
- Synchronous active-high reset
- `done` = 0, `data_out` = 0
