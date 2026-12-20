# Problem 229: Pipeline Register (2-stage)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a two-stage pipeline register. Data and a valid signal take exactly 2 clock cycles to propagate from input to output. Stage 1 latches data_in and valid_in on each rising clock edge. Stage 2 latches the Stage 1 outputs on the following rising clock edge. The outputs data_out and valid_out reflect the Stage 2 register values.

## Module Interface

```verilog
module pipeline_reg_2stage(
    input clk, input rst, input [7:0] data_in, input valid_in,
    output [7:0] data_out, output valid_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit data input
- `valid_in`: 1-bit valid signal input

**Outputs:**
- `data_out[7:0]`: 8-bit data output (delayed by 2 clock cycles)
- `valid_out`: 1-bit valid output (delayed by 2 clock cycles)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: both pipeline stages clear to 0 (data and valid).
  - Else:
    - Stage 1 registers latch data_in and valid_in.
    - Stage 2 registers latch Stage 1 outputs.
- data_out = Stage 2 data register
- valid_out = Stage 2 valid register

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Data appears at the output exactly 2 clock cycles after being presented at the input
- Follow standard synchronous design practices
