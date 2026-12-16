# Problem 228: 8-bit Hysteresis Comparator

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design an 8-bit comparator with hysteresis. The output goes high when the input crosses above the high threshold and goes low when it crosses below the low threshold. Between the two thresholds, the output holds its previous value. This prevents rapid toggling when the input is near a single threshold.

## Module Interface

```verilog
module hysteresis_comp(
    input clk, input rst, input [7:0] data_in, input [7:0] high_thresh, input [7:0] low_thresh,
    output output_level
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit input data value
- `high_thresh[7:0]`: 8-bit high threshold
- `low_thresh[7:0]`: 8-bit low threshold

**Outputs:**
- `output_level`: 1-bit output with hysteresis behavior

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `output_level` resets to 0.
  - If `data_in >= high_thresh`, `output_level` goes to 1.
  - If `data_in <= low_thresh`, `output_level` goes to 0.
  - If `low_thresh < data_in < high_thresh`, `output_level` holds its previous value.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The caller is responsible for ensuring `low_thresh < high_thresh`
- Follow standard synchronous design practices
