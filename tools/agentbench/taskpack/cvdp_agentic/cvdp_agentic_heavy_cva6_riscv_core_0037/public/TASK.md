# Task: cvdp_agentic_heavy_cva6_riscv_core_0037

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
The verification team has identified the following corner-case failures in our Instruction Re-aligner (`instr_realign.sv`) RTL:

1. **Incorrect compressed vs. whole-instruction extraction**  
   When a fetch crosses an unaligned boundary and the previous half-word belonged to a full 32-bit instruction, the logic zeroes out one slot or duplicates the other instead of correctly concatenating the upper half with the lower half.

2. **Back-to-back compressed instruction mis-handling**  
   If two 16-bit compressed instructions are back to back (e.g. one at the end of one 32-bit block, one at the start of the next), the second compressed instruction is dropped or treated as an unaligned half-word rather than being in the correct slot.

You’ll find:

  - The Instr Re-aligner RTL in `/code/core/instr_realign.sv`  
  - Configuration packages in  
    `/code/vendor/pulp-platform/common_cells/src/cf_math_pkg.sv`  
    `/code/core/include/config_pkg.sv`  
    `/code/core/include/cv64a6_imafdc_sv39_config_pkg.sv`  
    `/code/core/include/riscv_pkg.sv`  
    `/code/core/include/ariane_pkg.sv`  
    `/code/core/include/build_config_pkg.sv`  

Your task is to identify and fix these the realignment bugs in the Instruction Re-aligner.  
