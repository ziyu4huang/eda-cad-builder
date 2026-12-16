# Problem 225: 4-bit Round-Robin Arbiter

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a 4-bit round-robin arbiter. The arbiter receives 4 request lines and grants access to one requester at a time using one-hot encoding. The last granted requester gets the lowest priority, ensuring fair access among all requesters.

## Module Interface

```verilog
module round_robin_arb_4(
    input clk, input rst, input [3:0] req, output [3:0] grant
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `req[3:0]`: 4-bit request input (each bit represents a requester)

**Outputs:**
- `grant[3:0]`: 4-bit one-hot grant output (at most one bit high)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `grant` is 0 and the priority pointer resets to requester 0 (highest priority).
  - If any `req` bit is set, exactly one grant is asserted (one-hot).
  - The arbiter uses a rotating priority pointer. After granting requester N, the next priority starts from requester (N+1) mod 4.
  - If no requests are active, `grant` is 0.
  - Search order: starting from the priority pointer, scan circularly through requesters and grant the first active request found.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The grant output must be one-hot (at most one bit set at a time)
- Follow standard synchronous design practices
