# Task: cvdp_agentic_heavy_polyphony_0002

## Deliverable contract (read first)

This directory (`public/`) is the task's starting state. It mirrors the upstream `/code` working
directory: every starting file sits at its original relative path under that directory.

* Put the files you **create or modify** under `solution/`, keeping the same relative path they have,
  or should have, under `public/` — i.e. the part after `/code/` in the problem statement.
  Example: upstream `/code/rtl/top.sv` → `solution/rtl/top.sv`.
* Deliver only new or modified files, not unchanged starting files. A file in `solution/` with the same
  relative path as a starting file replaces it; any other file is added next to the starting files.
* Nothing else is graded: the evaluation compiles the upstream source list and runs the upstream
  test harness on (starting files + your `solution/`).
* `public/` carries a subset of the upstream repository: the files on the harness compile list (with
  their include files), the files the task asks you to change, and the paths the problem statement
  names. Other repository files are not included.

The problem statement below is the upstream prompt, verbatim. It was written for an agent that had
shell file-operation tools, so it speaks of absolute `/code/…` paths and of reading / writing files
directly; read those as paths relative to `public/` and deliver as described above.

## Problem statement (upstream prompt, verbatim)
The floating point adder (fm_3d_fadd) is a key component in the 3D graphics pipeline implementation in the Polyphony project. When tested against some **normal number values** given in the testbench, the adder results do not match the expected values.
Can you identify and fix the bugs of the adder? A testbench to identify the bugs and a document describing the overall behavior are available.

Note: In floating-point representation, normal numbers are values that have a non-zero exponent and an implicit leading 1 in the mantissa.

## Floating-Point Addition/Subtraction Algorithm

### Step-by-Step Procedure

This algorithm must be followed for correct operation:

1. **Unpack the operands**  
   Extract:
   - Sign (`S`)
   - Exponent (`E`)
   - Mantissa (`M`)

2. **Align the exponents**  
   - Identify the operand with the smaller exponent.
   - Right-shift its mantissa by the exponent difference to match the larger exponent.
   - Note: If the exponents are equal, compare the mantissa to determine which operand has the larger magnitude. This is necessary to correctly assign the result sign and to decide the proper order of operands for addition or subtraction

3. **Choose operation based on signs and i_adsb**  
   - If signs are the same: perform **addition**
   - If signs are different: perform **subtraction** of smaller from larger mantissa
   - Determine the correct result sign based on the magnitude of the operands and the operation.

4. **Normalize the result**  
   - If the result mantissa has a carry-out, shift right and increment exponent.
   - Else, if MSB is not 1, left-shift mantissa until MSB is 1 and decrement exponent per shift.
   - If exponent becomes less than 0, output is flushed to **zero**.

5. **Round the result** *(currently not used — truncation only)*

6. **Pack the result**  
   Compose {Sign, Exponent, Mantissa} into a 22-bit value.
