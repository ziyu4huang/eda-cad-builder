# Problem 203: 32-bit ALU

## Description

32-bit ALU with operations: ADD, SUB, AND, OR, XOR, SLT, SLL, SRL.

## Module Interface

```verilog
module alu_32bit(
    input [31:0] a,\n    input [31:0] b,\n    input [2:0] op,\n    output [31:0] result,\n    output zero
);
    // Your implementation here
endmodule
```

## Specification

32-bit ALU with operations: ADD, SUB, AND, OR, XOR, SLT, SLL, SRL.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
