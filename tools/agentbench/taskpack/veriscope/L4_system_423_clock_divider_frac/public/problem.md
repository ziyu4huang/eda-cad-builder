# Problem 423: Fractional Clock Divider

**Level**: 4 (System Design)
**Category**: clocking

## Description

Design a fractional clock divider that produces an output clock with a programmable division ratio. The divider supports integer division and an optional +0.5 fractional step.

## Module Interface

```verilog
module frac_clk_div(
    input clk,
    input rst,
    input [7:0] div_int,
    input div_frac,
    output reg clk_out
);
```

## Specification

- **Division ratio**: The output clock period is `(div_int + 0.5*div_frac)` input clock cycles per half-period of the output.
  - When `div_frac` = 0: The output toggles every `div_int` input clock cycles. The output period is `2 * div_int` input clocks.
  - When `div_frac` = 1: The output alternates between toggling after `div_int` and `div_int + 1` input clocks. This produces an average half-period of `div_int + 0.5` clocks, giving an average period of `2 * div_int + 1` clocks.

- **div_int**: Integer part of the half-period. Minimum value is 1. When div_int=1, div_frac=0, output toggles every clock cycle (divide by 2).

- **div_frac**: Fractional enable. When 1, adds a 0.5 step to the average half-period.

- **clk_out**: The divided output clock. Starts low after reset.

- **Parameter sampling**: `div_int` and `div_frac` are sampled once at the beginning of each output half-period.

- **Reset**: Synchronous active-high. `clk_out` = 0, counter reset.

## Example

- `div_int`=2, `div_frac`=0: clk_out toggles every 2 clk cycles. Period = 4 clk cycles (divide by 4).
- `div_int`=2, `div_frac`=1: clk_out toggles after 2 then 3 then 2 then 3 clk cycles. Average period = 5 clk cycles (divide by 5).
- `div_int`=1, `div_frac`=0: clk_out toggles every 1 clk cycle. Period = 2 clk cycles (divide by 2).

## Timing

- All operations are synchronous to the rising edge of `clk`.
