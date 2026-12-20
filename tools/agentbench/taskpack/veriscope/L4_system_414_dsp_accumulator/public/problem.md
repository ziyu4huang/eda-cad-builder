# Problem 414: DSP Accumulator with Saturation

**Level**: 4 (System Design)
**Category**: system

## Description

Design a DSP accumulator with saturation arithmetic, overflow detection, and multiple operating modes. All arithmetic is signed.

## Module Interface

```verilog
module dsp_acc(
    input clk,
    input rst,
    input signed [15:0] data_in,
    input valid_in,
    input [1:0] acc_mode,
    output reg signed [31:0] acc_out,
    output reg overflow,
    output reg valid_out
);
```

## Specification

### Modes (acc_mode)
- `2'b00` (ADD): acc_out = acc_out + sign_extended(data_in). Saturate on overflow.
- `2'b01` (SUB): acc_out = acc_out - sign_extended(data_in). Saturate on overflow.
- `2'b10` (CLEAR): acc_out = 0. Clears overflow flag.
- `2'b11` (LOAD): acc_out = sign_extended(data_in). Clears overflow flag.

### Saturation
- If an ADD or SUB operation would overflow (result exceeds 32-bit signed range), the accumulator saturates:
  - Positive overflow: acc_out = 32'h7FFF_FFFF (max positive)
  - Negative overflow: acc_out = 32'h8000_0000 (min negative)
- The `overflow` flag is set to 1 when saturation occurs and remains set until a CLEAR or LOAD operation (which clears it), or until reset.

### Operation
- When `valid_in` is asserted, the operation specified by `acc_mode` is performed on the next clock edge.
- `valid_out` is asserted for one cycle after each valid operation.
- When `valid_in` is not asserted, outputs hold their previous values (except `valid_out` which goes low).
- On reset: `acc_out=0`, `overflow=0`, `valid_out=0`.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
