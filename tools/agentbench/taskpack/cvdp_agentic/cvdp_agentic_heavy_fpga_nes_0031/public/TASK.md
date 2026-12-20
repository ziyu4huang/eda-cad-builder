# Task: cvdp_agentic_heavy_fpga_nes_0031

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
The verification team has identified **functional inconsistencies** in the `ppu_ri` module, which is responsible for interfacing the NES CPU with internal PPU state via memory-mapped registers such as control, status, scroll, and VRAM I/O ports.

While address decoding and signal routing appear to function, the module exhibits several incorrect behaviors during simulation:

* The **display control register (0x2001) does not properly set output signals** such as `spr_en_out` and `bg_en_out`. When valid data is written with appropriate enable and chip select signals, these outputs remain low, indicating incorrect register latching or decode logic.

* The **scroll register (0x2005) fails to latch horizontal and vertical fine/coarse scroll values correctly**. Despite two consecutive writes with differing data, the `fh_out` and `ht_out` signals do not update as expected, breaking expected background movement and alignment.

* The **VRAM and palette write control via address decoding (0x2007) fails to assert write signals correctly**. Specifically, when the high byte of `vram_a_in` matches `0x3F`, the `pram_wr_out` signal should be asserted, but remains low, indicating either an address comparison failure or write logic bug.

* The **control register (0x2000) does not correctly update critical control fields** such as `nvbl_en_out`, `spr_pt_sel_out`, and name table select signals (`h_out`, `v_out`). These remain at default values even after valid writes, indicating either byte select or latch logic issues.

* The **pattern table select and increment amount fields fail to reflect written values**, resulting in incorrect tile fetch addresses and faulty scroll behavior during rendering.

**You'll find**  
* The `ppu_ri` module contains the RTL implementation of this.
* The more detailed document regarding this module can be found in: `ppu_ri_documentation.md`

Provide appropriate fix to the required module to ensure proper behavior.
