# Problem 303: 8-Deep 8-Bit Stack with Push/Pop

**Level**: 3 (Module Design)
**Category**: memory

## Description

Design an 8-deep, 8-bit wide stack (LIFO) with push and pop operations, along with full and empty status flags.

## Module Interface

```verilog
module stack_8x8(
    input        clk,
    input        rst,
    input        push,
    input        pop,
    input  [7:0] data_in,
    output [7:0] data_out,
    output       full,
    output       empty
);
```

## Specification

- **Reset** (`rst` high, synchronous): Stack pointer resets to 0 (empty stack). `data_out` becomes `8'h00`.
- **Push**: When `push` is asserted and the stack is not full, write `data_in` onto the stack and increment the stack pointer.
- **Pop**: When `pop` is asserted and the stack is not empty, decrement the stack pointer (removing the top element).
- **data_out**: Always reflects the current top-of-stack value. When the stack is empty, `data_out` is `8'h00`.
- **full**: Asserted when the stack contains 8 elements.
- **empty**: Asserted when the stack contains 0 elements.
- If both `push` and `pop` are asserted simultaneously and the stack is neither empty nor full, perform both: write `data_in` to the current top-of-stack position (effectively replacing TOS) without changing the stack pointer.
- Push when full is ignored. Pop when empty is ignored.
- If both push and pop are asserted when empty, only push is performed. If both are asserted when full, only pop is performed.
