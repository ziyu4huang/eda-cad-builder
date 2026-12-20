# Problem 206: 8-bit Parallel-to-Serial Converter

**Level**: 2 (Sequential Logic)
**Category**: shift_registers

## Description

Design an 8-bit parallel-to-serial converter. When `load` is pulsed, the 8-bit `data_in` is latched into an internal shift register and the converter begins shifting out bits serially, MSB first. The `busy` signal is high during the 8-cycle transmission. After the last bit has been shifted out, `done` pulses high for exactly one clock cycle.

## Module Interface

```verilog
module par_to_ser_8(
    input clk, input rst, input load, input [7:0] data_in,
    output serial_out, output busy, output done
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `load`: 1-bit load pulse (active high, loads data and starts shifting)
- `data_in[7:0]`: 8-bit parallel data input

**Outputs:**
- `serial_out`: 1-bit serial data output (MSB first)
- `busy`: 1-bit output, high while shifting is in progress
- `done`: 1-bit output, pulses high for one clock cycle after the last bit has been shifted out

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, clear the shift register, set `busy=0`, `done=0`, `serial_out=0`.
  - If `load` is high, latch `data_in` into the shift register, set a bit counter to 8, set `busy=1`, and begin outputting the MSB on `serial_out`.
  - While `busy` is high, each clock cycle shifts the register left by one bit and decrements the bit counter. `serial_out` outputs the MSB of the shift register.
  - When the bit counter reaches 0, set `done=1` for one cycle and `busy=0`.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
- The first bit appears on `serial_out` on the same clock edge that `load` is sampled high
