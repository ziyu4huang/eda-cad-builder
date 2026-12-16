# Problem 204: ALU with Flags

## Description

8-bit ALU with zero, carry, and overflow flags.

## Module Interface

```verilog
module alu_flags(
    input [7:0] a,\n    input [7:0] b,\n    input [2:0] op,\n    output [7:0] result,\n    output zero,\n    output carry,\n    output overflow
);
    // Your implementation here
endmodule
```

## Specification

8-bit ALU with zero, carry, and overflow flags.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
