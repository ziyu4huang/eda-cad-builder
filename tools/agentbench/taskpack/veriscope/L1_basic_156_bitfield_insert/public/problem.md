# Problem 156: 8-bit Bitfield Insert

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a combinational circuit that inserts a variable-width bitfield from one 8-bit value into another 8-bit value at a specified bit position. The bits of the original value outside the insertion range remain unchanged.

## Module Interface

```verilog
module bitfield_insert(
    input [7:0] original,
    input [7:0] insert_val,
    input [2:0] start,
    input [2:0] width_m1,
    output [7:0] result
);
```

## Specification

**Inputs:**
- `original` (8-bit): The base value into which bits are inserted
- `insert_val` (8-bit): The value whose lower bits are inserted
- `start` (3-bit): The starting bit position (0 to 7) in the original value
- `width_m1` (3-bit): The width of the field minus 1 (0 to 7), so the actual width is `width_m1 + 1`

**Outputs:**
- `result` (8-bit): The original value with the specified bitfield replaced

**Behavior:**
- Extract the lower `(width_m1 + 1)` bits from `insert_val`
- Place them into `original` starting at bit position `start`
- Bits of `original` outside the range `[start + width_m1 : start]` remain unchanged
- If the insertion range extends beyond bit 7, the out-of-range bits are simply lost (only the bits that fall within [7:0] are written)

## Examples

| original | insert_val | start | width_m1 | result | Explanation |
|----------|-----------|-------|----------|--------|-------------|
| 0xFF     | 0x00      | 2     | 2        | 0xE3   | Clear bits [4:2] of 0xFF |
| 0x00     | 0xFF      | 0     | 7        | 0xFF   | Insert all 8 bits at position 0 |
| 0x00     | 0x0F      | 4     | 3        | 0xF0   | Insert 4 bits (0xF) at position 4 |
| 0xAA     | 0x05      | 1     | 2        | 0xA4   | Insert 3 bits (101) at position 1 |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The width of the bitfield is encoded as width minus 1 to fit in 3 bits (supporting widths 1 through 8)
