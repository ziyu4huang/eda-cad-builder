# Problem 147: Scan Chain 8-bit

## Description

8-bit scan chain for DFT.

## Module Interface

```verilog
module scan_chain(
    input clk,\n    input scan_en,\n    input scan_in,\n    input [7:0] data_in,\n    output scan_out,\n    output [7:0] data_out
);
    // Your implementation here
endmodule
```

## Requirements

- Implement according to specification
- Use synthesizable Verilog/SystemVerilog
- Test thoroughly

## Scoring

- Functional correctness: 100%
