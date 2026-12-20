# Problem 453: Triple Line Buffer for Video Processing

**Level**: 4 (System Design)
**Category**: video

## Description

Design a triple line buffer that stores 3 consecutive lines of 64 pixels each. This is a fundamental building block for video/image processing operations like convolution, edge detection, and filtering that require access to a vertical window of pixels.

## Module Interface

```verilog
module triple_line_buf(
    input             clk,
    input             rst,
    input  [7:0]      pixel_in,     // Input pixel (8-bit grayscale)
    input             pixel_valid,  // Input pixel valid
    output [7:0]      line0_out,    // Oldest line pixel at current x
    output [7:0]      line1_out,    // Middle line pixel at current x
    output [7:0]      line2_out,    // Newest line pixel at current x
    output            window_valid, // 3-line window is valid
    output [5:0]      pixel_x       // Current x position (0-63)
);
```

## Specification

### Line Buffer Organization

- 3 line buffers, each storing 64 pixels (8 bits each).
- Pixels are written sequentially: pixel 0, pixel 1, ..., pixel 63, then the line is complete and the next line begins.
- `pixel_x` tracks the current write position within the line (0-63).

### Operation

1. Pixels arrive one at a time via `pixel_in` when `pixel_valid=1`.
2. Each pixel is written to the current position in the newest line buffer.
3. `pixel_x` increments with each valid pixel, wrapping from 63 back to 0 (start of new line).
4. When a new line starts (pixel_x wraps to 0), the line buffers rotate:
   - The oldest line buffer becomes the new write target (overwritten with new data).
   - The previous newest becomes the middle, middle becomes oldest.
5. `line0_out` outputs the pixel at position `pixel_x` from the oldest stored line.
6. `line1_out` outputs the pixel at position `pixel_x` from the middle stored line.
7. `line2_out` outputs the pixel at position `pixel_x` from the newest stored line (being written).
8. `window_valid` becomes 1 after at least 2 complete lines have been written AND a valid pixel is being written. It indicates that line0_out, line1_out, and line2_out form a valid 3-pixel vertical window.

### Reset

- Synchronous active-high reset
- All line buffers cleared to 0
- pixel_x = 0, window_valid = 0
- Line counter = 0
