# Task: cvdp_agentic_heavy_fpga_nes_0021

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
The verification team has identified **functional inconsistencies** in the `apu_noise` module, which is responsible for generating NES-style noise-based audio output using programmable control registers, a timer-based shift register, and a gating mechanism for audio activity.

While register writes and control signals are being correctly received and decoded, the module exhibits several incorrect behaviors during simulation:

* The **output signal `noise_out` remains static or silent** even under valid conditions. In scenarios where proper timer settings, control register values, and enable signals are applied, no dynamic or toggled noise pattern is observed.

* The **short-mode configuration of the shift register** (used for generating pseudo-random noise patterns) does not behave as expected. Instead of producing the standard 93-step noise sequence, it generates a longer or incorrect pattern, indicating that the feedback tap logic may be incorrect.

* The **timer period selection logic produces invalid or misaligned reload values**. Specifically, the reload value for index 0 results in a stalled timer, and the remaining period indices are offset from their expected mappings. This disrupts the frequency and timing behavior of the noise output, resulting in incorrect pitch and phase relationships.

* The **`noise_out` signal fails to toggle properly** in cases where the shift register should be actively producing pseudo-random output and the length counter is enabled. Instead, the output remains stuck, suggesting incorrect gating or improper interaction between the shift register, timer, and output control path.

* The **active/inactive behavior tied to the length counter** appears to be functioning, but the internal logic gating the output does not align with the expected timing, leading to output dropouts or permanent silence even when length and enable signals are valid.

**You'll find**  
The RTL implementation of this block in:
* `/code/hw/src/cpu/apu/apu_noise.v`

The supporting instantiated modules are in following location
* `/code/hw/src/cpu/apu/apu_envelope_generator.v`
* `/code/hw/src/cpu/apu/apu_length_counter.v`
* `/code/hw/src/cpu/apu/apu_div.v`

Provide appropriate fix to the required module to ensure proper behavior.
