# Problem 221: Double-Buffer Register

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a double-buffered 8-bit register with two internal registers (front and back). Data is written to the back buffer and becomes visible on the output only after a swap operation exchanges the front and back buffers.

## Module Interface

```verilog
module double_buffer(
    input clk, input rst, input [7:0] data_in, input write_en, input swap,
    output [7:0] data_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit input data to write to back buffer
- `write_en`: 1-bit write enable for the back buffer
- `swap`: 1-bit signal to exchange front and back buffers

**Outputs:**
- `data_out[7:0]`: 8-bit output reflecting the front buffer contents

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, both front and back buffers are cleared to 0.
  - If `swap` is high (and `rst` is low): front and back buffers are exchanged (front gets old back value, back gets old front value). `swap` takes priority over `write_en`.
  - Else if `write_en` is high (and `swap` is low and `rst` is low): `data_in` is written to the back buffer. The front buffer is unchanged.
  - Otherwise, both buffers hold their current values.
- `data_out` always reflects the current value of the front buffer.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The swap operation is atomic: both front and back are exchanged simultaneously
- swap has priority over write_en when both are asserted simultaneously
- Follow standard synchronous design practices
