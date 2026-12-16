# Problem 110: 16-bit Population Count

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Design a population count (popcount) circuit that counts the number of bits set to 1 in a 16-bit input. The output is a 5-bit value representing the count, which can range from 0 (no bits set) to 16 (all bits set).

## Module Interface

```verilog
module popcount_16(
    input [15:0] data,
    output [4:0] count
);
```

## Specification

**Inputs:**
- `data` (16-bit): Input data word

**Outputs:**
- `count` (5-bit): Number of 1-bits in data (range 0 to 16)

**Examples:**

| data (hex) | data (binary)         | count |
|------------|-----------------------|-------|
| 0x0000     | 0000_0000_0000_0000   | 0     |
| 0xFFFF     | 1111_1111_1111_1111   | 16    |
| 0x0001     | 0000_0000_0000_0001   | 1     |
| 0x8000     | 1000_0000_0000_0000   | 1     |
| 0x5555     | 0101_0101_0101_0101   | 8     |
| 0xAAAA     | 1010_1010_1010_1010   | 8     |
| 0x00FF     | 0000_0000_1111_1111   | 8     |
| 0x1234     | 0001_0010_0011_0100   | 5     |

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The population count operation is also known as Hamming weight
- Output should be valid after propagation delay
