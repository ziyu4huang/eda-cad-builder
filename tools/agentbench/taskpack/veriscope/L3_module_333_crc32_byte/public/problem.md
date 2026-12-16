# Problem 333: CRC-32 Byte-at-a-time Calculator

**Level**: 3 (Module Design)
**Category**: error_detection

## Description

Design a CRC-32 calculator that processes one byte at a time. It uses the standard Ethernet polynomial (0x04C11DB7) and follows the standard Ethernet CRC-32 convention with bit reflection and final inversion.

## Module Interface

```verilog
module crc32_byte(
    input clk,
    input rst,
    input [7:0] data_in,
    input data_valid,
    input init,
    output reg [31:0] crc_out
);
```

## Specification

- **CRC polynomial**: 0x04C11DB7 (standard Ethernet CRC-32).
- **Init**: When `init` is asserted (synchronously), the internal CRC register is initialized to 32'hFFFFFFFF.
- **Data processing**: When `data_valid` is asserted and `init` is not asserted, one byte (`data_in`) is processed into the CRC. Input bits are processed LSB first (bit-reflected input). The CRC is computed using the reflected polynomial approach.
- **Output**: `crc_out` outputs the current CRC register value XORed with 32'hFFFFFFFF (final complement). The output is bit-reflected for standard Ethernet CRC compatibility.
- On reset (`rst` high), the CRC register is set to 32'hFFFFFFFF and `crc_out` reflects the complemented value (i.e., 32'h00000000 initially after XOR, but the internal register is all ones).
- The implementation should use the reflected polynomial 0xEDB88320 for LSB-first processing.

## Algorithm

For each byte, process 8 bits from LSB to MSB:
1. XOR the lowest bit of the current CRC with the current data bit.
2. If the result is 1, shift CRC right by 1 and XOR with 0xEDB88320.
3. If the result is 0, just shift CRC right by 1.

After all bits of the byte are processed, the CRC register holds the new state.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous, active-high.
- `init` takes priority over `data_valid` if both are asserted simultaneously.
