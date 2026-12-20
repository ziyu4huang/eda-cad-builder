# Problem 297: Unsigned 16-bit Divider (Sequential)

**Level**: 3 (Module Design)
**Category**: arithmetic

## Description

Design a sequential restoring division unit for unsigned 16-bit operands. The divider takes 16 clock cycles to complete a division operation.

## Module Interface

```verilog
module div_16bit_seq(
    input clk,
    input rst,
    input start,
    input [15:0] dividend,
    input [15:0] divisor,
    output reg [15:0] quotient,
    output reg [15:0] remainder,
    output reg done,
    output reg busy
);
```

## Specification

- On reset (`rst` high), all outputs are cleared, `busy` = 0, `done` = 0.
- When `start` is asserted (and `busy` is 0), the divider loads the dividend and divisor and begins the division process. `busy` is set to 1.
- The division uses a restoring division algorithm, processing one bit per clock cycle (16 cycles total).
- After 16 cycles, the result is available on `quotient` and `remainder`, `done` pulses high for one cycle, and `busy` returns to 0.
- `done` is high for exactly one clock cycle when the result is ready.
- **Divide by zero**: If the divisor is 0, the quotient should be 16'hFFFF and the remainder should equal the dividend. The operation still takes 16 cycles (or you may set `done` immediately on the next cycle with `quotient = 16'hFFFF` and `remainder = dividend`).
- A new `start` while `busy` is 1 should be ignored.
- `quotient` and `remainder` outputs hold their values until the next division completes.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is a synchronous active-high reset.
