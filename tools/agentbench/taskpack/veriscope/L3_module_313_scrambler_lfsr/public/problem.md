# Problem 313: Data Scrambler using LFSR

**Level**: 3 (Module Design)
**Category**: lfsr

## Description

Design a data scrambler that XORs 8-bit input data with an 8-bit LFSR-generated pseudo-random sequence. The LFSR uses the polynomial x^8 + x^6 + x^5 + x^4 + 1.

## Module Interface

```verilog
module scrambler_lfsr(
    input clk,
    input rst,
    input [7:0] data_in,
    input valid,
    output reg [7:0] data_out
);
```

## Specification

- On synchronous reset (`rst` high), the LFSR register is initialized to `8'hFF` (all ones) and `data_out` is cleared to `8'h00`.
- When `valid` is asserted:
  1. `data_out` is set to `data_in XOR lfsr` (the current LFSR value).
  2. The LFSR advances by 8 steps (one step per bit). Each step shifts the LFSR left by one bit, with the new bit 0 being `lfsr[7] XOR lfsr[5] XOR lfsr[4] XOR lfsr[3]` (corresponding to polynomial x^8 + x^6 + x^5 + x^4 + 1).
- When `valid` is not asserted, `data_out` holds its previous value and the LFSR state does not change.

### LFSR Step

For each of the 8 steps within one clock cycle:
```
feedback = lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3]
lfsr = {lfsr[6:0], feedback}
```

The LFSR advances 8 steps per valid data byte so that the scrambling sequence does not repeat for consecutive bytes.

## Design Notes

- All operations are synchronous to the rising edge of `clk`.
- The same scrambler applied twice (with the same LFSR seed) will recover the original data, since XOR is its own inverse.
- The LFSR must never be all zeros; the reset value of `8'hFF` ensures this.
