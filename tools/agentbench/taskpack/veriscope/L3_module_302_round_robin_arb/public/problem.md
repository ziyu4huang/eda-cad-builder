# Problem 302: 4-Input Round-Robin Arbiter

**Level**: 3 (Module Design)
**Category**: arbitration

## Description

Design a 4-input round-robin arbiter. On each clock cycle, if there are active requests, the arbiter grants exactly one requester using a round-robin priority scheme.

## Module Interface

```verilog
module round_robin_arb(
    input        clk,
    input        rst,
    input  [3:0] req,
    output [3:0] grant
);
```

## Specification

- On reset (`rst` high, synchronous), `grant` is `4'b0000` and the priority pointer resets to requester 0.
- Each clock cycle, if any bit in `req` is asserted, exactly one bit in `grant` is asserted.
- If no requests are active (`req == 4'b0000`), `grant` is `4'b0000`.
- The arbiter maintains a 2-bit priority pointer indicating which requester has highest priority.
- Starting from the current priority pointer, the arbiter searches in ascending order (with wrap-around) for the first active request and grants it.
- After a grant is issued, the priority pointer advances to the requester after the one just granted (i.e., `(granted_index + 1) % 4`).
- Only one grant bit is asserted at a time (one-hot output).

## Example

If the priority pointer is at 2 and `req = 4'b1010`:
- Search order: 2, 3, 0, 1
- Requester 3 (`req[3]`) is the first active request found starting from index 2 (req[2]=0, then req[3]=1)
- `grant = 4'b1000`
- Priority pointer advances to 0
