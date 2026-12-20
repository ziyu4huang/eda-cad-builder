# Problem 455: On-Chip Debug Interface (JTAG-like TAP)

**Level**: 4 (System Design)
**Category**: debug

## Description

Design a JTAG-like Test Access Port (TAP) controller with an instruction register, bypass register, and a debug data scan chain for reading/writing debug registers.

## Module Interface

```verilog
module debug_tap(
    input             tck,          // Test clock
    input             tms,          // Test mode select
    input             tdi,          // Test data in
    output            tdo,          // Test data out
    input             trst,         // Test reset (active high)
    input             clk,          // System clock
    input             rst,          // System reset
    output [7:0]      debug_addr,   // Debug register address
    output [31:0]     debug_data_out, // Data to write
    input  [31:0]     debug_data_in,  // Data read from debug
    output            debug_we,     // Write enable
    output            debug_re      // Read enable
);
```

## Specification

### TAP State Machine

Standard JTAG TAP state machine with 16 states, navigated by TMS on rising edge of TCK:

```
Test-Logic-Reset -> Run-Test/Idle -> Select-DR-Scan -> Capture-DR ->
Shift-DR -> Exit1-DR -> Pause-DR -> Exit2-DR -> Update-DR -> Run-Test/Idle

Test-Logic-Reset -> Run-Test/Idle -> Select-DR-Scan -> Select-IR-Scan ->
Capture-IR -> Shift-IR -> Exit1-IR -> Pause-IR -> Exit2-IR -> Update-IR ->
Run-Test/Idle
```

State transitions on rising edge of TCK based on TMS:
- Test-Logic-Reset: TMS=0 -> Run-Test/Idle; TMS=1 -> stay
- Run-Test/Idle: TMS=0 -> stay; TMS=1 -> Select-DR-Scan
- Select-DR-Scan: TMS=0 -> Capture-DR; TMS=1 -> Select-IR-Scan
- Capture-DR: TMS=0 -> Shift-DR; TMS=1 -> Exit1-DR
- Shift-DR: TMS=0 -> stay; TMS=1 -> Exit1-DR
- Exit1-DR: TMS=0 -> Pause-DR; TMS=1 -> Update-DR
- Pause-DR: TMS=0 -> stay; TMS=1 -> Exit2-DR
- Exit2-DR: TMS=0 -> Shift-DR; TMS=1 -> Update-DR
- Update-DR: TMS=0 -> Run-Test/Idle; TMS=1 -> Select-DR-Scan
- Select-IR-Scan: TMS=0 -> Capture-IR; TMS=1 -> Test-Logic-Reset
- Capture-IR: TMS=0 -> Shift-IR; TMS=1 -> Exit1-IR
- Shift-IR: TMS=0 -> stay; TMS=1 -> Exit1-IR
- Exit1-IR: TMS=0 -> Pause-IR; TMS=1 -> Update-IR
- Pause-IR: TMS=0 -> stay; TMS=1 -> Exit2-IR
- Exit2-IR: TMS=0 -> Shift-IR; TMS=1 -> Update-IR
- Update-IR: TMS=0 -> Run-Test/Idle; TMS=1 -> Select-DR-Scan

### Instruction Register (3-bit)

- Shifted in during Shift-IR (LSB first), updated on Update-IR.
- Instructions:
  - 3'b000: BYPASS - TDO passes through 1-bit bypass register
  - 3'b001: DEBUG_READ - Capture debug_data_in into DR, shift out. Assert debug_re on Capture-DR.
  - 3'b010: DEBUG_WRITE - Shift in {addr[7:0], data[31:0]} (40 bits total, LSB first). Assert debug_we on Update-DR.
  - 3'b111: BYPASS (default on reset)

### Data Register

- For BYPASS: 1-bit shift register
- For DEBUG_READ: 32-bit shift register. On Capture-DR, latches debug_data_in. Shifts out on Shift-DR (LSB first).
- For DEBUG_WRITE: 40-bit shift register {addr[7:0], data[31:0]}. Shifts in via TDI on Shift-DR (LSB first). On Update-DR, drives debug_addr, debug_data_out, debug_we for one TCK cycle.

### TDO

- TDO is driven on the falling edge of TCK.
- During Shift-IR: outputs LSB of instruction shift register.
- During Shift-DR: outputs LSB of selected data register.
- Otherwise: TDO = 0.

### Reset

- trst (active high) resets the TAP to Test-Logic-Reset state, IR to BYPASS (3'b111).
- rst resets system-side outputs (debug_we=0, debug_re=0).
