# Task: cvdp_agentic_heavy_rvx_0021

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
The verification team has identified the following functional and protocol failures in our machine timer RTL (`rvx_mtimer.v`):

1. **No timer progression or update**
   The main timer register (`mtime`) never increments, regardless of the `cr_en` enable signal. Manual writes to the timer low/high registers (`MTIMEL`, `MTIMEH`) do not affect the internal timer state.

2. **Compare and interrupt logic failures**
   The `mtimecmp` register is never updated by software writes, and the compare logic is non-functional: the interrupt output (`irq`) is either permanently low or triggers at the wrong time. The timer does not generate any interrupts when `mtime` meets or exceeds `mtimecmp`.

3. **Broken bus interface and register access**
   Handshake signals (`read_response`, `write_response`) are missing, stuck, or do not coordinate with valid bus activity. Reads from all mapped registers (`CR`, `MTIMEL`, `MTIMEH`, `MTIMECMP`) return invalid or static values unrelated to the real register state.

4. **Register update and address decode issues**
   Internal signals for register updates (`cr_update`, `mtime_l_update`, `mtimecmp_h_update`) are never asserted, and address/strobe logic is broken, blocking all register updates.

5. **Reset and initialisation problems**
   Registers such as `cr_en` do not reset to default, while others (`mtime`, `mtimecmp`) retain stale or undefined values after reset is released.

You’ll find:

* The RTL source in `/code/hardware/rvx_mtimer.v`
* Revise the RTL implementation to produce a corrected, self-contained Verilog `rvx_mtimer.v` module that fully conforms to the specification in `rvx_mtimer_spec.md` and resolves the bugs.


Your task is to identify and fix the timer, compare, interrupt, and bus interface logic to restore functional machine timer and protocol compliance for simulation and RISC-V integration.
