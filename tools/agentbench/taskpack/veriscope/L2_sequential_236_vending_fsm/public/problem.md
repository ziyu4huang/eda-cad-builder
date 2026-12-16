# Problem 236: Moore FSM Vending Machine (Simple)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a Moore FSM vending machine. The machine accepts 5-cent (nickel) and 10-cent (dime) coins. An item costs 15 cents. When the total inserted reaches or exceeds 15 cents, `dispense` goes high for one cycle and the machine returns to idle. If the total exceeds 15 cents, `change` also goes high for one cycle.

## Module Interface

```verilog
module vending_fsm(
    input clk, input rst, input coin_5, input coin_10,
    output dispense, output change
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `coin_5`: 1-bit input, asserted for one cycle when a nickel (5 cents) is inserted
- `coin_10`: 1-bit input, asserted for one cycle when a dime (10 cents) is inserted

**Outputs:**
- `dispense`: 1-bit output, high for one cycle when item is dispensed
- `change`: 1-bit output, high for one cycle when change (overpayment) is returned

**States:**
- IDLE (total = 0 cents)
- FIVE (total = 5 cents)
- TEN (total = 10 cents)
- FIFTEEN (total = 15 cents, dispense)
- TWENTY (total = 20 cents, dispense + change)

**Behavior:**
- On `posedge clk`:
  - If `rst`: go to IDLE state.
  - IDLE + coin_5 -> FIVE; IDLE + coin_10 -> TEN; IDLE + neither -> IDLE
  - FIVE + coin_5 -> TEN; FIVE + coin_10 -> FIFTEEN; FIVE + neither -> FIVE
  - TEN + coin_5 -> FIFTEEN; TEN + coin_10 -> TWENTY; TEN + neither -> TEN
  - FIFTEEN -> IDLE (one-cycle pulse)
  - TWENTY -> IDLE (one-cycle pulse)
- Moore outputs (depend only on state):
  - FIFTEEN: dispense=1, change=0
  - TWENTY: dispense=1, change=1
  - All other states: dispense=0, change=0
- Only one coin input should be asserted at a time (coin_5 and coin_10 are mutually exclusive).

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- FIFTEEN and TWENTY are transient states that automatically transition to IDLE on the next cycle
- Follow standard synchronous design practices
