# Problem 164: 8-bit Spread Bits

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that takes a 4-bit input and "spreads" each bit into every other bit position of an 8-bit output, inserting zeros in between. Each input bit is placed at an odd bit position in the output (positions 1, 3, 5, 7), while even bit positions (0, 2, 4, 6) are filled with zeros.

## Module Interface

```verilog
module spread_bits(
    input [3:0] data,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `data` (4-bit): The input value to spread

**Outputs:**
- `result` (8-bit): The spread result

**Behavior:**
- `result = {data[3], 1'b0, data[2], 1'b0, data[1], 1'b0, data[0], 1'b0}`
- Equivalently: result[7] = data[3], result[5] = data[2], result[3] = data[1], result[1] = data[0]
- All even bit positions (result[6], result[4], result[2], result[0]) are zero

## Examples

| data (bin) | result (bin)  | result (hex) | Notes            |
|------------|---------------|--------------|------------------|
| 0000       | 00000000      | 0x00         | All zeros        |
| 1111       | 10101010      | 0xAA         | All bits spread  |
| 1010       | 10001000      | 0x88         | Bits 3,1 set     |
| 0101       | 00100010      | 0x22         | Bits 2,0 set     |
| 1000       | 10000000      | 0x80         | Only MSB         |
| 0001       | 00000010      | 0x02         | Only LSB         |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Bit spreading is useful in interleaving operations and graphics processing
