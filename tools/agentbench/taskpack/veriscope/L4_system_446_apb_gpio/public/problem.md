# Problem 446: APB GPIO Controller

**Level**: 4 (System Design)
**Category**: peripheral

## Description

Design an APB (Advanced Peripheral Bus) slave peripheral implementing an 8-bit GPIO controller with interrupt support. The controller provides data output, direction control, interrupt enable, and interrupt status registers.

## Module Interface

```verilog
module apb_gpio(
    input clk,
    input rst,
    input [3:0] paddr,
    input [7:0] pwdata,
    input pwrite,
    input psel,
    input penable,
    output reg [7:0] prdata,
    output wire pready,
    input [7:0] gpio_in,
    output reg [7:0] gpio_out,
    output reg [7:0] gpio_oe,
    output wire gpio_irq
);
```

## Register Map

| Address | Name     | R/W | Description                          |
|---------|----------|-----|--------------------------------------|
| 0x0     | DATA     | R/W | Output data register                 |
| 0x4     | DIR      | R/W | Direction register (1=output, 0=input) |
| 0x8     | INT_EN   | R/W | Interrupt enable (per-bit)           |
| 0xC     | INT_STAT | R/W1C | Interrupt status (write-1-to-clear)  |

## Specification

### APB Protocol
- The module implements a simple APB slave with no wait states (`pready` is always 1 when selected).
- **Write**: Data is captured on the clock edge when `psel`, `penable`, and `pwrite` are all high.
- **Read**: Data is driven on `prdata` when `psel` is high and `pwrite` is low. The read data is available in the access phase (`penable` high).

### GPIO Data Register (0x0)
- Write: Sets the output data register (`gpio_out`).
- Read: Returns the current `gpio_in` value (reads the pin state, not the output register).

### Direction Register (0x4)
- Write: Sets the output enable register (`gpio_oe`).
- Read: Returns the current direction register value.
- Bit = 1: pin is output, Bit = 0: pin is input.
- Reset value: 0x00 (all inputs).

### Interrupt Enable Register (0x8)
- Write: Sets which GPIO pins can generate interrupts.
- Read: Returns the current interrupt enable value.
- Bit = 1: interrupt enabled for that pin.
- Reset value: 0x00 (all disabled).

### Interrupt Status Register (0xC)
- Read: Returns which pins have triggered interrupts.
- Write: Write-1-to-clear -- writing a 1 to a bit clears that interrupt status bit.
- An interrupt is triggered on a rising edge of `gpio_in` for enabled pins.
- `gpio_irq` is asserted when any bit in (INT_STAT & INT_EN) is non-zero.

### Interrupt Detection
- The module detects rising edges on `gpio_in` by comparing the current value with a registered previous value.
- A rising edge on bit N sets INT_STAT[N] if INT_EN[N] is set.
- INT_STAT bits remain set until explicitly cleared by software via write-1-to-clear.

### Reset Behavior
- On `rst` (synchronous, active-high), all registers are cleared to 0, outputs are deasserted.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- APB transactions complete in 2 cycles (setup + access), with `pready` always asserted.
