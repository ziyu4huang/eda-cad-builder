# Problem 439: 4x4 Keypad Matrix Scanner

**Level**: 4 (System Design)
**Category**: system

## Description

Design a 4x4 keypad matrix scanner that drives rows, reads columns, debounces key presses, and outputs a 4-bit key code.

## Module Interface

```verilog
module keypad_scan_4x4(
    input clk,
    input rst,
    input [3:0] col_in,
    output reg [3:0] row_out,
    output reg [3:0] key_code,
    output reg key_valid,
    output reg key_pressed
);
```

## Specification

### Keypad Matrix Layout

The 4x4 matrix maps to key codes 0-15:

| | Col 0 | Col 1 | Col 2 | Col 3 |
|---|---|---|---|---|
| Row 0 | 0 | 1 | 2 | 3 |
| Row 1 | 4 | 5 | 6 | 7 |
| Row 2 | 8 | 9 | 10 | 11 |
| Row 3 | 12 | 13 | 14 | 15 |

Key code = row * 4 + column.

### Scanning Operation

The scanner uses a two-state state machine (SCAN and DEBOUNCE). In the SCAN state, it cycles through the 4 rows. The dwell time per row is 4 clock cycles (to allow column signals to settle):

1. In the SCAN state, the state machine cycles through rows 0, 1, 2, 3.
2. For each row, `row_out` drives one row low (active low): row 0 = 4'b1110, row 1 = 4'b1101, row 2 = 4'b1011, row 3 = 4'b0111.
3. After asserting a row for 4 clock cycles (dwell time), the scanner samples `col_in`.
4. If any bit of `col_in` is LOW (active low), a key press is detected at that row/column intersection. If multiple columns are low, the lowest column index is selected.
5. After sampling row 3, the scanner transitions to the DEBOUNCE state for one clock cycle, then returns to SCAN starting from row 0.

A complete scan cycle therefore takes 17 clock cycles: 4 rows x 4 dwell cycles + 1 debounce cycle.

### Debouncing

Debounce processing happens in the DEBOUNCE state (one cycle after the last row is sampled). A key press must be detected consistently for 2 consecutive full scans (2 complete passes through all 4 rows detecting the same key) before it is accepted:

1. When a key is first detected during a scan, it is recorded as a "candidate" during the DEBOUNCE state.
2. On the next full scan, if the same key is detected again, the key is confirmed during DEBOUNCE:
   - `key_valid` pulses high for one clock cycle (during DEBOUNCE).
   - `key_code` is updated with the confirmed key code.
3. If a different key (or no key) is detected on the second scan, the candidate is replaced (or cleared).

### Outputs

- `row_out`: Active-low row drive signals. One row is driven low at a time.
- `key_code`: The 4-bit code of the last confirmed key press. Holds value until next confirmed key.
- `key_valid`: Pulses high for one clock cycle when a new key press is confirmed.
- `key_pressed`: High whenever any key is currently detected as pressed (before debounce confirmation). Goes low when no key is detected in the current scan.

### Reset

On reset: `row_out` = 4'b1110, `key_code` = 0, `key_valid` = 0, `key_pressed` = 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
