# Ethernet CRC-32 Generator/Checker

## Description
Design an Ethernet CRC-32 (FCS) generator and checker that processes a byte stream. The module computes the standard Ethernet CRC-32 using the polynomial 0x04C11DB7, with bit-reflection and final inversion as specified by the Ethernet standard.

## Module Interface

```verilog
module eth_crc32 (
    input clk,
    input rst,
    input [7:0] data_in,
    input data_valid,
    input is_last,
    output reg [31:0] crc_out,
    output reg crc_valid,
    output reg crc_error
);
```

## Behavior

### Reset
- `crc_out` = 0, `crc_valid` = 0, `crc_error` = 0.
- Internal CRC register initialized to 32'hFFFFFFFF.

### CRC Computation
- The standard Ethernet CRC-32 algorithm:
  1. Initialize CRC register to all 1s (32'hFFFFFFFF).
  2. For each input byte (when `data_valid` = 1): reflect the input byte (reverse bit order), then XOR each bit into the CRC LSB and reduce with the polynomial 0x04C11DB7 (reflected: 0xEDB88320).
  3. After the last byte: complement the CRC register, then reflect the result (reverse all 32 bits).

### Simplified byte-at-a-time algorithm (reflected)
For each byte, process bit-by-bit from LSB to MSB:
```
for each bit i = 0 to 7:
    if (crc[0] XOR data_bit[i]) == 1:
        crc = (crc >> 1) XOR 0xEDB88320
    else:
        crc = crc >> 1
```
Since we use the reflected polynomial, no explicit bit reflection of input/output is needed, but the final CRC is complemented (inverted).

### Output
- `crc_valid` is asserted for exactly one clock cycle after the last byte (when `is_last` and `data_valid` are both asserted). On this cycle, `crc_out` holds the final CRC value (complemented).
- `crc_error` is asserted along with `crc_valid` if the computed CRC does not equal 32'h2144DF1C (the "magic" residual when CRC is included in the checked data). For generation mode (data without CRC appended), `crc_error` is a don't-care. For checking mode (data + 4-byte CRC), `crc_error` = 0 means the data is valid.
- After `crc_valid` is asserted, the CRC register resets to 32'hFFFFFFFF for the next frame.

## Notes
- Synthesizable Verilog-2005 RTL required.
- The reflected polynomial 0xEDB88320 simplifies implementation since no bit reversal is needed on input bytes.
- Process bits from LSB to MSB of each byte.
