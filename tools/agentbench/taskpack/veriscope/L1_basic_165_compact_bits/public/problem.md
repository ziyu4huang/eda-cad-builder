# Problem 165: 8-bit Compact Bits

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that extracts every other bit from an 8-bit input, taking bits at even positions (0, 2, 4, 6), and compacts them into a 4-bit output. This is the inverse of the "spread bits" operation.

## Module Interface

```verilog
module compact_bits(
    input [7:0] data,
    output [3:0] result
);
```

## Specification

**Inputs:**
- `data` (8-bit): The input value to compact

**Outputs:**
- `result` (4-bit): The compacted result

**Behavior:**
- `result = {data[6], data[4], data[2], data[0]}`
- result[3] = data[6], result[2] = data[4], result[1] = data[2], result[0] = data[0]
- Odd bit positions (data[7], data[5], data[3], data[1]) are ignored

## Examples

| data (hex) | data (binary) | result (hex) | result (binary) | Notes                      |
|------------|---------------|--------------|-----------------|----------------------------|
| 0x00       | 00000000      | 0x0          | 0000            | All zeros                  |
| 0xFF       | 11111111      | 0xF          | 1111            | All even bits are 1        |
| 0xAA       | 10101010      | 0x0          | 0000            | Only odd bits set          |
| 0x55       | 01010101      | 0xF          | 1111            | All even bits set          |
| 0x01       | 00000001      | 0x1          | 0001            | Only bit 0                 |
| 0x44       | 01000100      | 0xA          | 1010            | Bits 6 and 2 set           |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Bit compaction is useful in de-interleaving operations and data extraction
