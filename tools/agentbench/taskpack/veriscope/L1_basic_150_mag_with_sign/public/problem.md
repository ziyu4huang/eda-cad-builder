# Problem 150: 8-bit Magnitude with Sign

**Level**: 1 (Basic Combinational Logic)
**Category**: data_conversion

## Description

Implement a module that converts an 8-bit two's complement signed value into sign-magnitude representation. The output consists of a 1-bit sign flag and a 7-bit unsigned magnitude. Since a 7-bit magnitude can only represent values 0-127, the special case of -128 (which has a true magnitude of 128) must be clamped to 127.

## Module Interface

```verilog
module mag_with_sign(
    input [7:0] twos_comp,
    output [6:0] magnitude,
    output sign
);
    // Your code here
endmodule
```

## Specification

**Inputs:**
- `twos_comp` (8-bit): Signed value in two's complement representation (range -128 to +127)

**Outputs:**
- `magnitude` (7-bit): Unsigned magnitude of the input (0 to 127)
- `sign` (1-bit): Sign flag, 0 for positive/zero, 1 for negative

Conversion rules:
- **Positive or zero** (twos_comp[7] == 0): `sign = 0`, `magnitude = twos_comp[6:0]`
- **Negative** (twos_comp[7] == 1): `sign = 1`, `magnitude = (-twos_comp)[6:0]`
  - The negation of twos_comp gives the positive magnitude
- **Special case** (twos_comp == 8'h80, i.e., -128): `sign = 1`, `magnitude = 7'd127` (clamped, since 128 cannot be represented in 7 bits)

## Examples

- `twos_comp = 0 (8'h00)`: `sign=0, magnitude=0`
- `twos_comp = 1 (8'h01)`: `sign=0, magnitude=1`
- `twos_comp = 127 (8'h7F)`: `sign=0, magnitude=127`
- `twos_comp = -1 (8'hFF)`: `sign=1, magnitude=1`
- `twos_comp = -127 (8'h81)`: `sign=1, magnitude=127`
- `twos_comp = -128 (8'h80)`: `sign=1, magnitude=127` (clamped)

## Notes

- This is a purely combinational circuit
- The sign bit is simply the MSB of the two's complement input
- For negative values (other than -128), the magnitude is obtained by negating the input
- The -128 case requires special handling due to the asymmetric range of two's complement
