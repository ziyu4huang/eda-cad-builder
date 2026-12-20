# 4-bit SISO Shift Register

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Problem Description

4-bit Serial-In Serial-Out shift register

## Module Interface

```verilog
module shift_reg_siso(
    input clk, input rst, input si, output so
);
```

## Specifications

**Inputs:**
- `clk`: 1-bit input
- `rst`: 1-bit input
- `si`: 1-bit input

**Outputs:**
- `so`: 1-bit output

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Follow standard synchronous design practices
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
