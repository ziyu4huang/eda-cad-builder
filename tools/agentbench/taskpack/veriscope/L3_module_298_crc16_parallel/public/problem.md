# Problem 298: CRC-16 Calculator (Parallel, 8-bit input)

**Level**: 3 (Module Design)
**Category**: encoding

## Description

Design a CRC-16-CCITT calculator that processes 8 bits of data per clock cycle using parallel XOR logic.

## Module Interface

```verilog
module crc16_parallel(
    input clk,
    input rst,
    input [7:0] data_in,
    input data_valid,
    input init,
    output reg [15:0] crc
);
```

## Specification

- **Polynomial**: CRC-16-CCITT, x^16 + x^12 + x^5 + 1 (hex representation: 0x1021).
- **Initial value**: When `init` is asserted, `crc` is loaded with 16'hFFFF.
- **Operation**: On each clock cycle where `data_valid` is 1, the CRC is updated by processing all 8 bits of `data_in` in parallel.
- **Bit ordering**: Data is processed MSB first (data_in[7] is processed first).
- On reset (`rst` high), `crc` is set to 16'hFFFF.
- If both `init` and `data_valid` are asserted on the same cycle, `init` takes priority (CRC is reloaded to 16'hFFFF, data is not processed).
- The CRC output is the current accumulated value and is available immediately (registered output updated each clock).

## CRC-16-CCITT Algorithm

For each bit `b` processed (MSB first):
1. `xor_bit = b XOR crc[15]`
2. Shift CRC left by 1
3. XOR bit 0 with `xor_bit`
4. XOR bit 5 with `xor_bit`
5. XOR bit 12 with `xor_bit`

For the parallel 8-bit implementation, all 8 bit operations are combined into a single set of XOR equations that compute the next CRC from the current CRC and 8 data bits.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
