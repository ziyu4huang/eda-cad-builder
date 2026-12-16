# Problem 442: 4-Entry Reorder Buffer

**Level**: 4 (System Design)
**Category**: processor

## Description

Design a 4-entry reorder buffer (ROB) that supports out-of-order completion with in-order retirement. The ROB tracks instructions from issue to retirement, allowing results to be written back out of order while maintaining program order for commitment.

## Module Interface

```verilog
module rob_4entry(
    input clk,
    input rst,
    input issue_en,
    input [1:0] issue_tag,
    input [2:0] issue_rd,
    input [15:0] issue_value,
    input complete_en,
    input [1:0] complete_tag,
    input [15:0] complete_value,
    output reg retire_en,
    output reg [2:0] retire_rd,
    output reg [15:0] retire_value,
    output reg retire_valid,
    output wire full
);
```

## Specification

### ROB Entry Structure
Each of the 4 ROB entries contains:
- **valid**: Entry is allocated
- **complete**: Result has been written back
- **rd** [2:0]: Destination register address
- **value** [15:0]: Result value (updated on completion)

### Operations

1. **Issue** (`issue_en`): Allocates a new ROB entry. `issue_tag` specifies which entry (0-3) to allocate. `issue_rd` is the destination register. `issue_value` is the initial value (typically not meaningful until completion). The entry is marked valid but not complete.

2. **Complete** (`complete_en`): Marks an existing ROB entry as complete. `complete_tag` identifies the entry. `complete_value` provides the computed result. The entry's value is updated and it is marked complete.

3. **Retire**: The ROB retires entries in order starting from a head pointer. On each clock cycle, if the entry at the head is both valid and complete, the ROB retires it: `retire_en` is asserted, `retire_rd` and `retire_value` reflect the entry's data, `retire_valid` is asserted, and the head pointer advances. If the head entry is not ready, no retirement occurs.

### Head/Tail Pointer Management
- A 2-bit `head` pointer tracks the next entry to retire (wraps around).
- A 2-bit `tail` pointer tracks the next entry to allocate (wraps around).
- `full` is asserted when all 4 entries are valid (the ROB cannot accept more issues).
- On issue, the tail pointer advances. On retire, the head pointer advances.

### Reset Behavior
- On `rst` (synchronous, active-high), all entries are invalidated, head and tail pointers are set to 0, and all outputs are deasserted.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- Issue and complete can happen in the same cycle for different entries.
- Retire output is registered (appears one cycle after the condition is met).
