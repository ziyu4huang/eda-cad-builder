# Problem 232: Majority Vote Filter (3-sample)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a majority vote filter that samples a single-bit input and outputs the majority value of the last 3 samples. This is useful for filtering glitches on noisy digital signals. If 2 or more of the last 3 samples are 1, the output is 1; otherwise the output is 0.

## Module Interface

```verilog
module majority_filter_3(
    input clk, input rst, input data_in, output data_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in`: 1-bit input signal to be filtered

**Outputs:**
- `data_out`: 1-bit filtered output (majority of last 3 samples)

**Behavior:**
- Maintain a 3-bit shift register of the most recent samples.
- On `posedge clk`:
  - If `rst` is high: shift register clears to 3'b000.
  - Else: shift in `data_in` (new sample enters at one end, oldest sample drops off).
- `data_out` = majority vote of the 3 bits in the shift register.
  - Majority(a, b, c) = (a & b) | (b & c) | (a & c)
- After reset, the shift register contains all zeros, so data_out = 0.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The majority function can be implemented as combinational logic on the shift register outputs
- Follow standard synchronous design practices
