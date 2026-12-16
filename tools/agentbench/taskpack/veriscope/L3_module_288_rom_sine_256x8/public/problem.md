# Problem 288: ROM Lookup Table (256x8, Sine Wave)

**Level**: 3 (Module Design)
**Category**: memory

## Problem Description

Implement a synchronous ROM that stores a 256-entry sine lookup table with 8-bit resolution. The table represents one full period of a sine wave, scaled and offset to the unsigned range 0-255.

## Module Interface

```verilog
module rom_sine_256x8(
    input clk,
    input [7:0] addr,
    output reg [7:0] data
);
```

## Specification

- The ROM has 256 entries addressed by `addr[7:0]`.
- Output `data` is registered (synchronous read on `posedge clk`).
- The stored values represent `sin(2*pi*addr/256)` scaled to 8-bit unsigned: `round(127.5 + 127.5 * sin(2*pi*addr/256))`.
- Key reference values (addr -> data):
  - addr=0 -> 128 (sin(0) = 0, midpoint)
  - addr=64 -> 255 (sin(pi/2) = 1, maximum)
  - addr=128 -> 128 (sin(pi) = 0, midpoint)
  - addr=192 -> 0 (sin(3*pi/2) = -1, minimum)
- Use an `initial` block to fill a `reg` array, or a `case` statement.

## Requirements

- Use Verilog-2005 only (no SystemVerilog).
- Synchronous read on `posedge clk`.
- The ROM contents must be hardcoded (no file I/O).
