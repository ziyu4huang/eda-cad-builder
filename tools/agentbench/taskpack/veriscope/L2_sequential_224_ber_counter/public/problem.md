# Problem 224: Bit Error Rate Counter

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design a bit error rate (BER) counter that compares an expected bit stream against a received bit stream and counts the total number of bits compared and the number of bit errors.

## Module Interface

```verilog
module ber_counter(
    input clk, input rst, input expected, input received, input valid,
    output [15:0] error_count, output [15:0] total_count
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `expected`: 1-bit expected data bit
- `received`: 1-bit received data bit
- `valid`: 1-bit input indicating a valid comparison cycle

**Outputs:**
- `error_count[15:0]`: 16-bit count of bit errors detected
- `total_count[15:0]`: 16-bit count of total bits compared

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, both `error_count` and `total_count` reset to 0.
  - If `valid` is high:
    - Increment `total_count` by 1.
    - If `expected` != `received`, also increment `error_count` by 1.
  - If `valid` is low, both counters hold their values.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Counters are 16 bits wide, supporting up to 65535 comparisons
- Follow standard synchronous design practices
