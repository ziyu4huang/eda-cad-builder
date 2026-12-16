# Problem 149: 8-bit Odd Parity Checker

**Level**: 1 (Basic Combinational Logic)
**Category**: bit_manipulation

## Description

Implement an odd parity checker for a 9-bit word consisting of 8 data bits and 1 parity bit. In an odd parity scheme, the total number of 1-bits across all 9 bits (data + parity) should be odd. The module outputs an error signal that is asserted when the parity check fails (i.e., when the total number of 1-bits is even).

## Module Interface

```verilog
module odd_parity_check(
    input [8:0] data_with_parity,
    output error
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `data_with_parity` (9-bit): Combined data and parity word (bit arrangement is not prescribed -- the checker simply verifies the total count of 1s across all 9 bits)

**Outputs:**
- `error` (1-bit): Asserted high (1) when the odd parity check fails

The parity check is straightforward:
- XOR all 9 bits together
- If the XOR result is 1 (odd number of 1s), parity is valid: `error = 0`
- If the XOR result is 0 (even number of 1s), parity is invalid: `error = 1`

Therefore: `error = ~(^data_with_parity)`

## Examples

- `data_with_parity = 9'b000000001`: One 1-bit (odd) -> `error = 0`
- `data_with_parity = 9'b000000000`: Zero 1-bits (even) -> `error = 1`
- `data_with_parity = 9'b111111111`: Nine 1-bits (odd) -> `error = 0`
- `data_with_parity = 9'b000000011`: Two 1-bits (even) -> `error = 1`

## Notes

- This is a purely combinational circuit
- The XOR reduction operator `^` in Verilog computes the XOR of all bits
- Odd parity means the total count of 1s (including the parity bit) must be odd
