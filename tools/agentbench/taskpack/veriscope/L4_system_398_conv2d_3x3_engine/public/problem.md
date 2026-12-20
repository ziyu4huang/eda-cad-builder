# 3x3 Convolution Engine with Line Buffers

## Description
Design a 3x3 2D convolution engine that processes a stream of 8-bit unsigned pixels using signed 8-bit kernel coefficients. The engine uses two internal line buffers to maintain three rows of pixel data, and outputs the convolution result as a signed 16-bit value.

## Module Interface

```verilog
module conv2d_3x3 (
    input clk,
    input rst,
    input [7:0] pixel_in,
    input pixel_valid,
    input signed [7:0] kernel_0,
    input signed [7:0] kernel_1,
    input signed [7:0] kernel_2,
    input signed [7:0] kernel_3,
    input signed [7:0] kernel_4,
    input signed [7:0] kernel_5,
    input signed [7:0] kernel_6,
    input signed [7:0] kernel_7,
    input signed [7:0] kernel_8,
    input [7:0] img_width,
    output reg signed [15:0] pixel_out,
    output reg out_valid
);
```

## Kernel Layout
```
kernel_0 kernel_1 kernel_2
kernel_3 kernel_4 kernel_5
kernel_6 kernel_7 kernel_8
```

## Behavior

- On reset, all internal state and outputs are cleared. `out_valid` = 0.
- `img_width` specifies the number of pixels per row (1-255). It must be at least 3 for valid convolution.
- Pixels are streamed in row-major order, one per clock when `pixel_valid` = 1.
- The engine uses internal row buffers to store previous rows of pixel data.
- The engine starts producing valid outputs on the third row when the column position is >= 2 (i.e., when a full 3x3 window is available). The output is registered and appears on the same clock edge that the triggering pixel is processed.
- For each valid output, the convolution result is:
  ```
  pixel_out = sum over i,j of (window[i][j] * kernel[i*3+j])
  ```
  where `window[i][j]` is zero-extended to signed 9 bits before multiplication with the signed 8-bit kernel.
- The 3x3 window is formed from row buffers for the top two rows and the current input (plus previously stored pixels in the current row) for the bottom row. The bottom-right pixel of the window uses `pixel_in` directly.
- `out_valid` is asserted for `(img_width - 2)` pixels per row, for `(num_rows - 2)` rows (no padding, valid-only convolution).
- When `pixel_valid` is deasserted, the engine holds its state and waits.
- At the end of each row, the row buffers shift: the oldest row is discarded, the middle row becomes the oldest, and the current row becomes the middle row.

## Notes
- Synthesizable Verilog-2005 RTL required.
- Row buffers can be implemented as register arrays.
- The output is signed 16-bit to accommodate negative kernel values.
- `img_width` must be at least 3.
