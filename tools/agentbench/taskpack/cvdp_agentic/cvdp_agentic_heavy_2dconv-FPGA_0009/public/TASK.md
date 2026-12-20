# Task: cvdp_agentic_heavy_2dconv-FPGA_0009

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
You’ll find the Convolutor RTL in `/code/src/verilog/Modules/Convolutor/Convolutor.v`

The verification team has identified several functional mismatches in the 3×3 convolution engine:

* **Output framing & sign inversion**
  The top–level output bus is driven straight from the full-width accumulation register, so no intended bit-width slicing or MSB inversion occurs.

* **Image-buffer update omission**
  In “pixel-streaming” mode, the line buffer shifts its existing entries correctly but never latches the newest incoming triplet at the tail of the buffer.

* **Kernel-buffer update omission**
  In “coefficient-programming” mode, the coefficient shift register performs the shift but similarly fails to capture the new triplet at the end of its buffer.

* **Partial-sum overwrite instead of accumulate**
  The first partial-sum register is overwritten on each loop iteration rather than summing all four tapped products, so only the last product contributes.

* **Center-tap missing from final sum**
  The final accumulation step adds only the two 2×2 partial sums and omits the single center product, yielding a 2×2 convolution instead of the intended 3×3.

**Task:**
Review `Convolutor.v` and implement these corrections:

1. **Proper output slicing & inversion**
2. **Complete line-buffer loading for image and kernel data**
3. **True accumulation in the first summation stage**
4. **Include the center coefficient product in the final result**

**Deliverables:**  
Corrected RTL code with all functional fixes  
