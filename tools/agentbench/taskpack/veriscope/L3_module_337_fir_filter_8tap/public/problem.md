# Problem 337: 8-tap FIR Filter

**Level**: 3 (Module Design)
**Category**: dsp

## Description

Design an 8-tap FIR (Finite Impulse Response) filter with signed 8-bit input data and signed 8-bit coefficients. The coefficients are loadable through a separate write interface.

## Module Interface

```verilog
module fir_8tap(
    input clk,
    input rst,
    input signed [7:0] data_in,
    input data_valid,
    input signed [7:0] coeff_in,
    input [2:0] coeff_addr,
    input coeff_we,
    output reg signed [18:0] data_out,
    output reg out_valid
);
```

## Specification

- The filter computes: `y[n] = sum(coeff[k] * x[n-k])` for k = 0 to 7.
- **Coefficients**: 8 signed 8-bit coefficients stored in an internal register array. Loaded via `coeff_in`, `coeff_addr` (0-7), and `coeff_we`. Coefficient writes are synchronous.
- **Data input**: When `data_valid` is asserted, `data_in` is shifted into the delay line and a new output is computed. The delay line holds the 8 most recent input samples.
- **Output**: `data_out` is the 19-bit signed sum of all 8 products (8-bit x 8-bit = 16-bit each, summing 8 values needs up to 19 bits). The output is registered.
- **out_valid**: Asserted for one cycle when a new `data_out` is available (one cycle after `data_valid`).
- On reset (`rst` high), the delay line is cleared to all zeros, all coefficients are cleared to 0, `data_out` is 0, and `out_valid` is 0.
- `coeff[0]` multiplies the newest sample `x[n]`, `coeff[7]` multiplies the oldest sample `x[n-7]`.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous, active-high.
- Coefficient loading and data processing can occur simultaneously.
