# Task: cvdp_agentic_swizzler_0001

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
Design a `swizzler` module in SystemVerilog within a file `swizzler.sv` at the location: `rtl/swizzler.sv`. Refer to the specification provided in `docs/swizzler_specification.md` and ensure you understand its content. The specification details an advanced lane remapping mechanism (swizzling) that performs the following operations:

- **Data Unpacking:** Unpacks a flattened input data bus into an array of lanes.
- **Swizzle Mapping Unpacking:** Converts a flat, encoded swizzle map into an array, where each element indicates the source lane for a particular output lane.
- **Lane Remapping:** Rearranges the input lanes according to the swizzle map. If the `bypass` signal is asserted, the module passes the lanes through unchanged.
- **Parity Checking (Optional):** Computes the parity for each remapped lane and asserts an error signal if any lane’s parity is nonzero, based on the `ENABLE_PARITY_CHECK` parameter.
- **Output Packing:** Packs the remapped lanes back into a flat output bus.
- **Output Registering (Optional):** Registers the output data on the rising edge of the clock if `REGISTER_OUTPUT` is enabled.

Generate the complete RTL code that implements the `swizzler` module with all the features described above.
