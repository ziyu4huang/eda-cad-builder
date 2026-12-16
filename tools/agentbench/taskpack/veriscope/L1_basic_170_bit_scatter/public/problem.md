# Problem 170: 8-bit Bit Scatter

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that scatters (deposits) the bits of a 4-bit data input into an 8-bit result at positions indicated by the set bits of an 8-bit mask. The lowest data bit goes to the position of the lowest set mask bit, the next data bit goes to the next set mask bit position, and so on. Positions where the mask bit is 0 produce a 0 in the result.

## Module Interface

```verilog
module bit_scatter(
    input [3:0] data,
    input [7:0] mask,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `data` (4-bit): Source bits to scatter
- `mask` (8-bit): Bit mask indicating which positions in the result receive data bits

**Outputs:**
- `result` (8-bit): The scattered output

**Behavior:**
- Scan the mask from bit 0 to bit 7
- For each set bit in the mask, assign the next bit from `data` (starting from data[0])
- If the mask has fewer than 4 set bits, only that many data bits are used
- If the mask has more than 4 set bits, the extra positions receive 0
- Positions where the mask bit is 0 always produce 0 in the result

## Examples

**Example 1:** data=4'b1010, mask=8'b10100101
- Mask set positions (low to high): 0, 2, 5, 7
- result[0] = data[0] = 0
- result[2] = data[1] = 1
- result[5] = data[2] = 0
- result[7] = data[3] = 1
- All other positions = 0
- result = 8'b10000100 = 0x84

**Example 2:** data=4'b1111, mask=8'b00001111
- Mask set positions: 0, 1, 2, 3
- result = 8'b00001111 = 0x0F

**Example 3:** data=4'b0001, mask=8'b10000000
- Mask set position: 7
- result[7] = data[0] = 1
- result = 8'b10000000 = 0x80

| data   | mask       | result     |
|--------|------------|------------|
| 4'b1010 | 8'b10100101 | 8'b10000100 |
| 4'b1111 | 8'b00001111 | 8'b00001111 |
| 4'b0001 | 8'b10000000 | 8'b10000000 |
| 4'b0000 | 8'b11111111 | 8'b00000000 |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- This operation is the inverse of bit gather (extract) and is related to the x86 PDEP instruction
- If the mask has more than 4 set bits, the additional positions beyond data[3] are filled with 0
