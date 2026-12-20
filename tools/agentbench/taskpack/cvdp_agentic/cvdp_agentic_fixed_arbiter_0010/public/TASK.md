# Task: cvdp_agentic_fixed_arbiter_0010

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

The problem statement below is the upstream prompt, verbatim. It was written for an agent that had
shell file-operation tools, so it speaks of absolute `/code/…` paths and of reading / writing files
directly; read those as paths relative to `public/` and deliver as described above.

## Problem statement (upstream prompt, verbatim)
Modify the fixed_priority_arbiter module(`rtl/fixed_priority_arbiter.sv`) to support Active Grant Tracking, Manual Clear, and Enable Control.

## Functional Enhancements

1. **Enable Control**
   - Add a new input `enable`.
   - Arbitration logic must only operate when `enable` is high.
   - If `enable` is low, the outputs must retain their previous values.

2. **Manual Clear**
   - Add a new input `clear`.
   - When `clear` is asserted, all outputs (`grant`, `valid`, `grant_index`, and `active_grant`) must reset to their default values, similar to `reset`.

3. **Active Grant Tracking**
   - Add a new output `active_grant`.
   - This must reflect the current granted request index in binary format, even during priority override.

## Modified Interface

### Inputs
- `enable`: Arbiter enable control  
- `clear`: Manual clear control  

### Outputs
- `active_grant[2:0]`: Reflects the currently granted request index

---
