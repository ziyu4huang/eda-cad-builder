# Task: cvdp_agentic_heavy_corundum_0002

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
The top-level module located at `/code/fpga/lib/eth/example/S10DX_DK/fpga_10g/rtl/eth_mac_quad_wrapper.v` instantiates the `xcvr_ctrl` module, which is not implemented in the project.

The `xcvr_ctrl` module should manage transceiver reconfiguration sequences for high-speed serial links. It must implement a state machine that performs PMA configuration loading, initial adaptation, and continuous adaptation when the PLL locks, while providing a standard reconfiguration interface to the transceiver IP.

Develop the Verilog RTL implementation of the `xcvr_ctrl` module according to the specifications in `/code/docs/specs_xcvr_ctrl.md` and the way the module is instantiated in the design. Add the module in a file `/code/fpga/lib/eth/example/S10DX_DK/fpga_10g/rtl/xcvr_ctrl.v`
