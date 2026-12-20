# Problem 248: 4-bit Decade Counter (BCD 0-9)

**Level**: 2 (Sequential Logic)
**Category**: counters

## Description

Design a 4-bit BCD decade counter that counts from 0 to 9. When the counter is at 9 and is enabled, it wraps to 0 on the next clock edge and produces a one-cycle carry pulse. The carry output can be used to cascade multiple decade counters.

## Module Interface

```verilog
module decade_counter_4bit(
    input clk, input rst, input enable,
    output [3:0] count, output carry
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `enable`: 1-bit enable signal

**Outputs:**
- `count[3:0]`: 4-bit BCD counter value (0-9)
- `carry`: 1-bit carry output, high for one cycle during the 9->0 transition

**Behavior:**
- On `posedge clk`:
  - If `rst` is high: count <= 0, carry <= 0
  - Else if `enable` is high:
    - If count == 9: count <= 0, carry <= 1
    - Else: count <= count + 1, carry <= 0
  - Else: carry <= 0 (carry only pulses when enabled)
- The carry output is registered and lasts exactly one clock cycle
- count stays in BCD range (0-9); never reaches 10-15

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The carry pulse is synchronous and registered
- Follow standard synchronous design practices
