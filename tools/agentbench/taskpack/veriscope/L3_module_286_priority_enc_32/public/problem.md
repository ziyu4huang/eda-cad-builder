# Problem 286: Priority Encoder (32-input)

**Level**: 3 (Module Design)
**Category**: alu

## Description

Design a combinational 32-input priority encoder that finds the position of the highest-priority (most significant) set bit.

## Module Interface

```verilog
module priority_enc_32(
    input  [31:0] req,
    output [4:0]  enc,
    output        valid
);
```

## Specification

- **Input** `req`: 32-bit request vector. Bit 31 has the highest priority, bit 0 has the lowest priority.
- **Output** `enc`: 5-bit encoded position of the highest-priority set bit. For example, if bit 31 is set, `enc = 5'd31`. If only bit 0 is set, `enc = 5'd0`.
- **Output** `valid`: Asserted (`1`) when at least one bit in `req` is set. De-asserted (`0`) when `req` is all zeros. When `valid` is 0, `enc` should be `5'd0`.
- This is a purely **combinational** design (no clock input).
- The encoder always reports the **most significant** (leftmost) set bit position.
