# Problem 436: CRC Hardware Accelerator (CRC-8/CRC-16/CRC-32)

**Level**: 4 (System Design)
**Category**: system

## Description

Design a CRC hardware accelerator that computes CRC checksums one byte at a time. The accelerator supports configurable polynomial width (8, 16, or 32 bits) and configurable polynomial value.

## Module Interface

```verilog
module crc_accel(
    input clk,
    input rst,
    input [31:0] cfg_poly,
    input [1:0] cfg_width,
    input [7:0] data_in,
    input data_valid,
    input init,
    output reg [31:0] crc_out
);
```

## Specification

### Configuration

- `cfg_width` selects the CRC width:
  - 2'b00: CRC-8 (8-bit CRC, polynomial in cfg_poly[7:0])
  - 2'b01: CRC-16 (16-bit CRC, polynomial in cfg_poly[15:0])
  - 2'b10: CRC-32 (32-bit CRC, polynomial in cfg_poly[31:0])
  - 2'b11: Reserved (treat as CRC-8)

- `cfg_poly` holds the polynomial (without the implicit leading 1 bit). For example:
  - CRC-8: 0x07 (x^8 + x^2 + x + 1)
  - CRC-16-CCITT: 0x1021
  - CRC-32 (Ethernet): 0x04C11DB7

### Init Signal

When `init` is asserted (high for one cycle), the internal CRC register is cleared to all zeros. `init` takes priority over `data_valid`.

### CRC Computation

When `data_valid` is asserted and `init` is not asserted, the accelerator processes one byte (`data_in`) using a serial bit-by-bit XOR-shift algorithm:

For each bit of `data_in` (MSB first, i.e., bit 7 down to bit 0):
1. Compute `xor_bit` = MSB of current CRC register XOR current data bit.
2. Shift the CRC register left by 1.
3. If `xor_bit` is 1, XOR the CRC register with the polynomial.

The CRC register width is determined by `cfg_width`:
- CRC-8: Only bits [7:0] of the register are used. The MSB checked is bit 7. After computation, bits [31:8] of `crc_out` are 0.
- CRC-16: Only bits [15:0] of the register are used. The MSB checked is bit 15. After computation, bits [31:16] of `crc_out` are 0.
- CRC-32: All 32 bits are used.

### Output

`crc_out` always reflects the current value of the internal CRC register (zero-extended to 32 bits for CRC-8 and CRC-16).

### Reset

On reset: `crc_out` = 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
