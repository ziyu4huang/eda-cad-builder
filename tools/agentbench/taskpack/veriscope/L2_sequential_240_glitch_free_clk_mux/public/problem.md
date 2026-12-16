# Problem 240: Glitch-Free Clock Mux (2-input)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a glitch-free 2-input clock multiplexer. The classic technique synchronizes the select signal to each clock domain's falling edge and uses AND-OR gating to prevent glitches during switching. When sel=0, output clk0; when sel=1, output clk1.

## Module Interface

```verilog
module glitch_free_clk_mux(
    input clk0, input clk1, input rst, input sel,
    output clk_out
);
```

## Specification

**Inputs:**
- `clk0`: 1-bit first clock input
- `clk1`: 1-bit second clock input
- `rst`: 1-bit asynchronous reset (active high)
- `sel`: 1-bit select signal (0 = clk0, 1 = clk1)

**Outputs:**
- `clk_out`: 1-bit selected clock output

**Behavior:**
The glitch-free clock mux works as follows:

1. For clk0 path:
   - sel0_sync: On the falling edge of clk0, sample (~sel & ~sel1_out), where sel1_out is the synchronized select for clk1 path.
   - On reset, sel0_sync = 1 (clk0 selected by default).
   - gated_clk0 = clk0 & sel0_sync

2. For clk1 path:
   - sel1_sync: On the falling edge of clk1, sample (sel & ~sel0_out), where sel0_out is the synchronized select for clk0 path.
   - On reset, sel1_sync = 0.
   - gated_clk1 = clk1 & sel1_sync

3. Output: clk_out = gated_clk0 | gated_clk1

This ensures that one clock is fully deasserted before the other is enabled, preventing glitches.

**Reset behavior:**
- On reset: sel0_sync=1 (clk0 active), sel1_sync=0 (clk1 inactive), so clk_out follows clk0.

## Notes

- This circuit uses negedge (falling edge) for the synchronizers, not posedge
- Use non-blocking assignments (<=) in always blocks
- The cross-coupling between the two paths ensures mutual exclusion
- For testbench simplicity, both clocks run at the same frequency but may be phase-shifted
- Follow standard synchronous design practices
