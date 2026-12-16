# Problem 426: Pixel Processing Pipeline

**Level**: 4 (System Design)
**Category**: system

## Description

Design a 3-stage pixel processing pipeline that performs brightness adjustment followed by thresholding. The pipeline processes 8-bit grayscale pixels.

## Module Interface

```verilog
module pixel_pipeline(
    input clk,
    input rst,
    input [7:0] pixel_in,
    input valid_in,
    input signed [7:0] brightness_offset,
    input [7:0] threshold,
    output reg [7:0] pixel_out,
    output reg valid_out
);
```

## Specification

### Pipeline Stages

**Stage 1 (Input Register):** Register the input pixel, brightness_offset, threshold, and valid_in. All inputs are captured into pipeline registers on the rising clock edge.

**Stage 2 (Brightness Adjust):** Add the signed brightness_offset to the registered pixel value. The result is clamped to the range [0, 255]:
- If the sum exceeds 255, clamp to 255.
- If the sum is less than 0, clamp to 0.
The clamped result and the registered threshold are stored in stage 2 pipeline registers.

**Stage 3 (Threshold):** Compare the brightness-adjusted pixel against the registered threshold:
- If the adjusted pixel is greater than or equal to the threshold, output 255.
- If the adjusted pixel is less than the threshold, output 0.
The result appears on `pixel_out` with `valid_out` indicating validity.

### Latency

The total pipeline latency from input to output is exactly 3 clock cycles. Each `valid_in` pulse produces a corresponding `valid_out` pulse 3 cycles later.

### Reset

On synchronous active-high reset, all pipeline registers are cleared to zero and `valid_out` is deasserted.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
