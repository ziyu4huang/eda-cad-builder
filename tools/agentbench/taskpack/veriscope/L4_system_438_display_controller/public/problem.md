# Problem 438: 8x8 LED Matrix Display Controller (Double-Buffered)

**Level**: 4 (System Design)
**Category**: system

## Description

Design an 8x8 LED matrix display controller with double buffering. The controller scans through rows to multiplex the display and supports writing pixel data to a back buffer that can be swapped to become the display (front) buffer.

## Module Interface

```verilog
module led_matrix_ctrl(
    input clk,
    input rst,
    input [2:0] row_addr,
    input [7:0] col_data,
    input write_en,
    input swap_buf,
    output reg [7:0] row_select,
    output reg [7:0] col_drive,
    output reg frame_done
);
```

## Specification

### Double Buffer Architecture

The controller maintains two 8x8 frame buffers (buffer A and buffer B):
- **Front buffer**: Currently being displayed (scanned).
- **Back buffer**: Being written to by the host.

A pointer tracks which buffer is front and which is back. On `swap_buf`, the buffers swap roles.

### Write Interface

When `write_en` = 1, write `col_data` into the back buffer at the row addressed by `row_addr` (0-7). Each row stores 8 bits of column data. Writes only affect the back buffer; the front buffer display continues uninterrupted.

### Display Scanning

The controller continuously scans the front buffer, one row per clock cycle:
1. A 3-bit scan counter increments each clock cycle (0, 1, 2, ..., 7, 0, 1, ...).
2. `row_select` is a one-hot encoded output: only the bit corresponding to the current scan row is set to 1.
   - Scan row 0: `row_select` = 8'b00000001
   - Scan row 1: `row_select` = 8'b00000010
   - Scan row 7: `row_select` = 8'b10000000
3. `col_drive` outputs the column data from the front buffer for the current scan row.

### Frame Done

`frame_done` pulses high for one clock cycle when the scan counter wraps from row 7 back to row 0 (i.e., one complete frame has been scanned).

### Buffer Swap

When `swap_buf` is asserted (high for one cycle), the front and back buffer pointers swap at the next clock edge. The scan counter is NOT reset on swap; scanning continues seamlessly.

### Reset

On reset:
- Both buffers are cleared to all zeros.
- Scan counter = 0.
- `row_select` = 8'b00000001.
- `col_drive` = 8'h00.
- `frame_done` = 0.
- Buffer A is front, buffer B is back.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
