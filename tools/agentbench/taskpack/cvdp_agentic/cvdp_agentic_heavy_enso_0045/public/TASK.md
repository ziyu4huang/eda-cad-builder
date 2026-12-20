# Task: cvdp_agentic_heavy_enso_0045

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
A submodule verification was executed for the `rate_limiter` module using the testbench located in `/code/hardware/tests/`, and the behavior was not as expected. 

In tests `3` and `4`, the testbench raised an error:
    - In test `3`, both `conf_rl_valid` and `conf_rl_data.enable` were set to 1 for 1 cycle, then set them to 0, and the numerator was slightly smaller than the denominator. The test was active for 15 cycles. This raised errors in both `in_pkt_ready` and `out_pkt_ready` signals.
    - In test `4`, with `conf_rl_valid` at 0 and `conf_rl_data.enable` at 1, the previous values of numerator and denominator should remain unchanged in the RTL. During the 15 cycles of the test, 4 errors were reported, 3 in `in_pkt_ready` and 1 in `out_pkt_valid`.

Fix the required RTL files without changing the testbench files so that the tests that validate the `rate_limiter` module do not raise errors.
