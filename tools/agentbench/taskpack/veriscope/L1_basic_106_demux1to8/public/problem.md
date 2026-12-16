# Problem 106: 1-to-8 Demultiplexer

**Level**: 1 (Basic Combinational Logic)
**Category**: multiplexers

## Description

Design a 1-to-8 demultiplexer that routes a single input bit to one of 8 output lines based on a 3-bit select signal. All non-selected output lines should be driven to 0.

## Module Interface

```verilog
module demux1to8(
    input in,
    input [2:0] sel,
    output [7:0] y
);
```

## Specification

**Inputs:**
- `in` (1-bit): Input signal to be routed
- `sel` (3-bit): Select signal choosing the output line (0-7)

**Outputs:**
- `y` (8-bit): Output bus where only the selected bit carries the input value

**Truth Table (when in=1):**

| sel | y[7:0]   |
|-----|----------|
| 000 | 00000001 |
| 001 | 00000010 |
| 010 | 00000100 |
| 011 | 00001000 |
| 100 | 00010000 |
| 101 | 00100000 |
| 110 | 01000000 |
| 111 | 10000000 |

When `in=0`, all outputs are 0 regardless of `sel`.

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- Output should be valid after propagation delay
