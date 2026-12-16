# Problem 140: 4-bit Priority Resolver

**Level**: 1 (Basic Combinational Logic)
**Category**: encoders_decoders

## Description

Implement a 4-bit priority resolver that grants access to only the highest-priority active request. The output is a one-hot signal indicating which request is granted.

## Module Interface

```verilog
module priority_resolver_4(
    input [3:0] req,
    output [3:0] grant
);
```

## Specification

**Inputs:**
- `req` (4-bit): Request lines, where bit 3 has the highest priority and bit 0 has the lowest priority

**Outputs:**
- `grant` (4-bit): One-hot grant output. Only the bit corresponding to the highest-priority active request is set.

The priority resolver examines the request input and asserts exactly one grant bit corresponding to the highest-priority (most significant) active request. If no requests are active (`req = 4'b0000`), no grants are asserted (`grant = 4'b0000`).

Priority order (highest to lowest): bit 3 > bit 2 > bit 1 > bit 0.

## Examples

- `req = 4'b0000`: `grant = 4'b0000` (no requests)
- `req = 4'b0001`: `grant = 4'b0001` (only bit 0 active)
- `req = 4'b0110`: `grant = 4'b0100` (bit 2 is highest active)
- `req = 4'b1010`: `grant = 4'b1000` (bit 3 is highest active)
- `req = 4'b1111`: `grant = 4'b1000` (bit 3 is highest active)

## Notes

- This is a purely combinational circuit
- No clock or reset signals needed
- The output is always one-hot or zero
- Output should be valid after propagation delay
