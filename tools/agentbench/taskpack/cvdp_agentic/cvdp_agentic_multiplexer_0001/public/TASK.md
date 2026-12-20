# Task: cvdp_agentic_multiplexer_0001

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
Design a `multiplexer` module in SystemVerilog within a file `multiplexer.sv` at the location: `rtl/multiplexer.sv`. Refer to the specification provided in `docs/multiplexer_specification.md` and ensure you understand its content. The specification details the functionality of a configurable multiplexer with the following parameters:

- **DATA_WIDTH**: Configurable data width of inputs.
- **NUM_INPUTS**: Number of input channels.
- **REGISTER_OUTPUT**: Option to register the output for pipelining.
- **HAS_DEFAULT**: Determines if a default value is used when `sel` exceeds `NUM_INPUTS`.
- **DEFAULT_VALUE**: The default output value when `HAS_DEFAULT` is enabled.

The module takes a `clk` and `rst_n` signal for synchronous reset behavior. It selects one of the `NUM_INPUTS` data inputs based on `sel`. If `bypass` is high, it forces `out` to always select `inp_array[0]`. The output is either combinational or registered based on `REGISTER_OUTPUT`.

Generate the complete RTL code that implements the `multiplexer` with the described behavior, ensuring that the code is optimized for performance and area efficiency.
