# Problem 332: 8-Input Fixed-Priority Arbiter with Request Masking

**Level**: 3 (Module Design)
**Category**: arbitration

## Description

Design an 8-input fixed-priority arbiter with request masking. The arbiter grants access to the highest-priority active (unmasked) requestor. Priority is fixed with bit 0 having the highest priority and bit 7 having the lowest.

## Module Interface

```verilog
module priority_arb_8(
    input clk,
    input rst,
    input [7:0] req,
    input [7:0] mask,
    output reg [7:0] grant,
    output reg grant_valid
);
```

## Specification

- **Inputs**:
  - `req[7:0]`: Request signals from 8 sources. Bit 0 is highest priority, bit 7 is lowest.
  - `mask[7:0]`: Mask signals. When `mask[i]` is 1, `req[i]` is masked (disabled/ignored).
- **Outputs**:
  - `grant[7:0]`: One-hot grant output. Exactly one bit is set if any unmasked request is active.
  - `grant_valid`: Asserted when at least one unmasked request is active and a grant is issued.
- The effective request is `req & ~mask`. The arbiter grants the lowest-numbered bit that is set in the effective request.
- On reset (`rst` high), `grant` is 0 and `grant_valid` is 0.
- Grant outputs are registered (updated on rising clock edge).

## Timing

- All outputs are synchronous to the rising edge of `clk`.
- `rst` is synchronous, active-high.
