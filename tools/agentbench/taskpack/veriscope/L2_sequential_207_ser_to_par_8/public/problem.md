# Problem 207: 8-bit Serial-to-Parallel Converter

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Description

Design an 8-bit serial-to-parallel converter. When `start` is pulsed, the circuit begins capturing bits from `serial_in` on each subsequent clock cycle, MSB first. After 8 bits have been received, `done` pulses high for one clock cycle and `data_out` holds the assembled byte. The `data_out` value is held until the next conversion completes or the circuit is reset.

## Module Interface

```verilog
module ser_to_par_8(
    input clk, input rst, input serial_in, input start,
    output [7:0] data_out, output done
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `serial_in`: 1-bit serial data input (MSB arrives first)
- `start`: 1-bit start pulse (active high, begins capture)

**Outputs:**
- `data_out[7:0]`: 8-bit assembled parallel data output
- `done`: 1-bit output, pulses high for one clock cycle when 8 bits have been captured

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, clear internal registers, set `data_out=0`, `done=0`.
  - If `start` is high, reset the bit counter to 8 and begin capturing on the next clock edge. The bit on `serial_in` during the `start` cycle is NOT captured.
  - While capturing (bit counter > 0), each clock cycle shifts `serial_in` into the shift register from the right (MSB first), and decrements the bit counter.
  - When the bit counter reaches 0 (8 bits captured), `done` pulses high for one cycle and `data_out` holds the assembled byte.
  - `data_out` retains its value until the next completed capture or reset.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
- The first serial bit is captured on the clock edge after `start`, not the same edge
