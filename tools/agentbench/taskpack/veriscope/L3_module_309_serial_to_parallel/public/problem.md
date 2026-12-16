# Problem 309: 8-bit Serial to Parallel Converter

**Level**: 3 (Module Design)
**Category**: serial

## Description

Design an 8-bit serial-to-parallel converter that collects serial input bits (MSB first) and outputs a complete parallel byte when all 8 bits have been received.

## Module Interface

```verilog
module serial_to_parallel_8(
    input clk,
    input rst,
    input serial_in,
    input valid_in,
    output reg [7:0] parallel_out,
    output reg valid_out
);
```

## Specification

- On synchronous reset (`rst` high), the shift register, bit counter, `parallel_out`, and `valid_out` are all cleared to zero.
- When `valid_in` is asserted on a clock edge, the `serial_in` bit is shifted into the shift register (MSB first). A 3-bit counter tracks how many bits have been received.
- After 8 valid bits have been shifted in, `parallel_out` is updated with the collected byte and `valid_out` is asserted for exactly one clock cycle. The counter resets to begin collecting the next byte.
- `valid_out` is high for only one cycle when a complete byte is ready, then returns low.
- When `valid_in` is low, the shift register and counter hold their values unchanged; `valid_out` is low.

## Design Notes

- The first serial bit received is the MSB (bit 7) of the output byte.
- All operations are synchronous to the rising edge of `clk`.
