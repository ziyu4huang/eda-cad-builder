# Task: cvdp_agentic_heavy_enso_0054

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
A submodule verification was executed for `hash_func` module using the testbench located in `/code/hardware/tests/`, and the behavior was not as expected. 

The `hash_func` module performs a custom hash operation of eight steps:

- **Step 1**: It splits the 96-bit `key` into three 32-bit words (the 32-bit LSB are used for `a`, 32-bit MSB are used for `c` and the middle 32 bits are used for `b`) and initializes `a`, `b`, and `c` by adding each word to `32’hdeadbefb` fixed value and `initval` (with 32-bit wrap-around).

- All remaining steps follow the same template—pipeline the two “old” registers into their next versions, then update the third via $`dst = (dst ⊕ src) − { src[bp-1:0], src[31:bp] }`$ (wrapping to 32 bits), changing only dst, src, and the split index (bp):

  - **Step 2**: `dst=c1`, `src=b`, `bp=18`
  - **Step 3**: `dst=a2`, `src=c1`, `bp=21`
  - **Step 4**: `dst=b3`, `src=a2`, `bp=7`
  - **Step 5**: `dst=c4`, `src=b3`, `bp=16`
  - **Step 6**: `dst=a5`, `src=c4`, `bp=28`
  - **Step 7**: `dst=b6`, `src=a5`, `bp=18`
  - **Final**: `dst=hashed`, `src=b6`, `bp=8`. The XOR operation must be done between `c6` and `b6`, instead of `hashed` and `b6`.

Fix the required RTL files without changing the testbench files so that the tests that validate the `hash_func` module do not raise errors.
