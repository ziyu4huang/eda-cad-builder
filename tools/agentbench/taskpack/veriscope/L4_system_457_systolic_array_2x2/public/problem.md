# Problem 457: 2x2 Systolic Array for Matrix Multiplication

**Level**: 4 (System Design)
**Category**: dsp

## Description

Design a 2x2 systolic array that computes matrix multiplication C = A * B, where A and B are 2x2 matrices with unsigned 8-bit elements, and C has unsigned 20-bit elements.

## Module Interface

```verilog
module systolic_2x2(
    input             clk,
    input             rst,
    input             start,
    input  [7:0]      a00, a01, a10, a11,  // Matrix A elements
    input  [7:0]      b00, b01, b10, b11,  // Matrix B elements
    output [19:0]     c00, c01, c10, c11,  // Matrix C = A*B results
    output            done                  // Computation complete
);
```

## Specification

### Matrix Multiplication

Compute C = A * B where:
```
A = | a00  a01 |    B = | b00  b01 |
    | a10  a11 |        | b10  b11 |

C = | a00*b00 + a01*b10    a00*b01 + a01*b11 |
    | a10*b00 + a11*b10    a10*b01 + a11*b11 |
```

### Systolic Array Architecture

The array consists of 4 processing elements (PEs) arranged in a 2x2 grid:
```
PE(0,0) -- PE(0,1)
  |          |
PE(1,0) -- PE(1,1)
```

Each PE performs: accumulate += a_in * b_in, then passes a_in right and b_in down.

### Timing

Data flows through the systolic array with staggered timing:

**Cycle 0 (start)**: Latch all inputs, clear accumulators.
**Cycle 1**:
- PE(0,0) receives a00, b00: acc = a00*b00
- PE(0,1) receives nothing yet (staggered)
- PE(1,0) receives nothing yet (staggered)
- PE(1,1) receives nothing yet (staggered)

**Cycle 2**:
- PE(0,0) receives a01, b10: acc += a01*b10
- PE(0,1) receives a00 (from PE(0,0)), b01: acc = a00*b01
- PE(1,0) receives a10, b00 (from PE(0,0)): acc = a10*b00
- PE(1,1) receives nothing yet

**Cycle 3**:
- PE(0,1) receives a01 (from PE(0,0)), b11: acc += a01*b11
- PE(1,0) receives a11, b10 (from PE(0,0)): acc += a11*b10
- PE(1,1) receives a10 (from PE(1,0)), b01 (from PE(0,1)): acc = a10*b01

**Cycle 4**:
- PE(1,1) receives a11 (from PE(1,0)), b11 (from PE(0,1)): acc += a11*b11
- Done! Assert `done` for 1 cycle, outputs valid.

### Operation

1. When `start=1`, inputs are latched, accumulators cleared, computation begins.
2. After 4 clock cycles, `done` is asserted for 1 cycle.
3. C outputs hold their values until the next computation completes.
4. New computation can be started any time by asserting `start`.

### Reset

- Synchronous active-high reset
- All outputs to 0, done = 0
