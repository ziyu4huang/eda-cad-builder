# Problem 310: 8-bit Parallel to Serial Converter

**Level**: 3 (Module Design)
**Category**: serial

## Description

Design an 8-bit parallel-to-serial converter that loads an 8-bit parallel value and shifts it out one bit at a time, MSB first.

## Module Interface

```verilog
module parallel_to_serial_8(
    input clk,
    input rst,
    input [7:0] parallel_in,
    input load,
    output reg serial_out,
    output reg busy
);
```

## Specification

- On synchronous reset (`rst` high), the shift register, bit counter, `serial_out`, and `busy` are all cleared to zero.
- When `load` is asserted and the module is not busy (`busy == 0`), the 8-bit `parallel_in` value is loaded into an internal shift register. The `busy` signal goes high on the next clock edge and remains high while bits are being shifted out.
- Starting from the clock cycle after loading, `serial_out` outputs one bit per clock cycle, MSB (bit 7) first, for 8 clock cycles total.
- After all 8 bits have been shifted out, `busy` returns to 0 and `serial_out` returns to 0.
- If `load` is asserted while `busy` is high, the load request is ignored.

### Timing

Assume `load` is asserted at cycle N:
- Cycle N+1: `busy` = 1, `serial_out` = bit 7 (MSB)
- Cycle N+2: `busy` = 1, `serial_out` = bit 6
- ...
- Cycle N+8: `busy` = 1, `serial_out` = bit 0 (LSB)
- Cycle N+9: `busy` = 0, `serial_out` = 0

## Design Notes

- All operations are synchronous to the rising edge of `clk`.
- The module uses a 3-bit counter to track which bit is being output.
