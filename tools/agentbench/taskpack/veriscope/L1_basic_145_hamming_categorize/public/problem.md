# Problem 145: 8-bit Hamming Weight Categorizer

## Description

Implement a circuit that counts the number of set bits (Hamming weight / population count) in an 8-bit input and classifies the bit pattern.

## Module Interface

```verilog
module hamming_categorize(
    input [7:0] data,
    output [3:0] count,
    output is_zero,
    output is_one_hot,
    output is_all_ones
);
```

## Specification

- `count` [3:0]: Number of set bits in `data` (range 0 to 8)
- `is_zero`: 1 if `data == 8'h00` (no bits set)
- `is_one_hot`: 1 if exactly one bit is set (count == 1)
- `is_all_ones`: 1 if `data == 8'hFF` (all bits set)

## Examples

| data   | count | is_zero | is_one_hot | is_all_ones |
|--------|-------|---------|------------|-------------|
| 0x00   | 0     | 1       | 0          | 0           |
| 0x01   | 1     | 0       | 1          | 0           |
| 0x80   | 1     | 0       | 1          | 0           |
| 0x03   | 2     | 0       | 0          | 0           |
| 0xA5   | 4     | 0       | 0          | 0           |
| 0xFF   | 8     | 0       | 0          | 1           |
