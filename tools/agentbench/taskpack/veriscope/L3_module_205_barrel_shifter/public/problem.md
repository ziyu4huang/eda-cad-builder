# Problem 205: Barrel Shifter

## Description

8-bit barrel shifter. dir=0: left shift, dir=1: right shift.

## Module Interface

```verilog
module barrel_shifter(
    input [7:0] in,\n    input [2:0] shift,\n    input dir,\n    output [7:0] out
);
    // Your implementation here
endmodule
```

## Specification

8-bit barrel shifter. dir=0: left shift, dir=1: right shift.

## Requirements

- Implement the module according to the specification
- Use synthesizable Verilog/SystemVerilog
- Follow standard coding practices
- Ensure correct timing behavior

## Scoring

- Functional correctness: 100%
