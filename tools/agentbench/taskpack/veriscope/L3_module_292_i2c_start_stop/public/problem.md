# Problem 292: I2C Start/Stop Condition Generator

**Level**: 3 (Module Design)
**Category**: serial_comm

## Problem Description

Implement a module that generates I2C start and stop conditions on the SCL and SDA lines using a small FSM.

## Module Interface

```verilog
module i2c_start_stop(
    input clk,
    input rst,
    input generate_start,
    input generate_stop,
    output reg scl,
    output reg sda,
    output reg busy
);
```

## Specification

- **Idle state**: Both `scl` and `sda` are HIGH (bus released). `busy` = 0.

- **Start condition** (triggered by `generate_start` when not busy):
  The I2C start condition is defined as SDA transitioning from HIGH to LOW while SCL is HIGH.
  Sequence (one clock cycle per step):
  1. Ensure `scl` = 1, `sda` = 1 (setup)
  2. Pull `sda` LOW while `scl` stays HIGH (the actual start condition)
  3. Pull `scl` LOW (prepare for data transfer)
  4. Return to not-busy state with `scl` = 0, `sda` = 0

- **Stop condition** (triggered by `generate_stop` when not busy):
  The I2C stop condition is defined as SDA transitioning from LOW to HIGH while SCL is HIGH.
  Sequence (one clock cycle per step):
  1. Ensure `scl` = 0, `sda` = 0 (setup)
  2. Raise `scl` HIGH while `sda` stays LOW
  3. Raise `sda` HIGH while `scl` stays HIGH (the actual stop condition)
  4. Return to idle state with `scl` = 1, `sda` = 1, `busy` = 0

- `busy` is HIGH during the entire generation sequence.
- `generate_start` and `generate_stop` are ignored while `busy` is HIGH.
- Active-high synchronous reset: sets `scl` = 1, `sda` = 1, `busy` = 0.

## Requirements

- Use Verilog-2005 only (no SystemVerilog).
- Synchronous design clocked on `posedge clk`.
