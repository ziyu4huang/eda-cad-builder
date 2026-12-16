# Problem 237: Hamming Decoder 7-4

## Description

Hamming(7,4) decoder with error correction.

## Module Interface

```verilog
module hamming_decoder(
    input [6:0] code,\n    output [3:0] data,\n    output error,\n    output corrected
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
