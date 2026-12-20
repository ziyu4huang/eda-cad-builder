# Problem 231: Two-Process Synchronizer (2-FF)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a classic 2-flip-flop synchronizer used for clock domain crossing. An asynchronous single-bit input is sampled through two cascaded flip-flops clocked by the destination domain clock. This reduces the probability of metastability propagating to downstream logic.

## Module Interface

```verilog
module synchronizer_2ff(
    input clk, input rst, input async_in, output sync_out
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input (destination domain clock)
- `rst`: 1-bit synchronous reset (active high)
- `async_in`: 1-bit asynchronous input signal

**Outputs:**
- `sync_out`: 1-bit synchronized output

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: both stage registers clear to 0.
  - Else:
    - Stage 1 flip-flop samples `async_in`.
    - Stage 2 flip-flop samples the Stage 1 output.
- `sync_out` = Stage 2 flip-flop output.
- The synchronized output appears 2 clock cycles after the input changes.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- This is the standard technique for synchronizing asynchronous signals
- Follow standard synchronous design practices
