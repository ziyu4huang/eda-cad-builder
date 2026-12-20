# Task: cvdp_agentic_heavy_RISC-V_0002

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
The **RV32I** Core is a five-stage, in-order RV32I processor intended for embedded and FPGA targets.
Its pipeline (Fetch → Decode → Execute → MemoryAccess → WriteBack) is written in synthesizable Verilog and verified with a small Cocotb/Verilator harness. Formal assertions inside the RTL catch single-cycle corner cases, while the test bench exercises higher-level scenarios such as traps, interrupts, and data-hazard forwarding.

All RTL lives under **`/code/rtl/`**. The top module is defined within `rv32i_core.v`.

The focus of this task is the machine-mode **Control & Status Register (CSR) block**.
The CSR engine maintains all M-mode CSRs (`mstatus`, `mie/mip`, `mepc`, `mcause`, …) and handles trap entry/exit, interrupt prioritization, and the full Zicsr read/modify/write instruction set. Three latent issues cause the dedicated CSR test suite to fail; your goal is to isolate and correct them so that the suite passes again.

---

### Test-Suite Overview

1. **`test_trap_pc_capture`**
   *Checks* – `mepc` must capture the faulting PC.
   *Stimulus* – Inject an illegal instruction at `PC = 0x100`; one cycle after `o_go_to_trap_q` asserts, `o_return_address` must read back `0x100`.

2. **`test_interrupt_priority`**
   *Checks* – When multiple IRQs are pending, external IRQs must be taken ahead of timer IRQs.
   *Stimulus* – Assert external and timer IRQs together (all masks enabled); after trap entry, `MCAUSE` read should be `0x8000_000B`.

3. **`test_csr_write_protect`**
   *Checks* – `CSRRCI` on **MIE** must clear the selected bit (logical clear).
   *Stimulus* – Pre-load `MIE` with bits 11/7/3 high; execute `CSRRCI imm=11`; reading `MIE` should show bit 11 cleared.

---

### Bug Summary

|  #  | Observed Failure (Observed behaviour)                                                                |
| :-: | ---------------------------------------------------------------------------------------------------- |
|  1  | `test_trap_pc_capture` reports that the saved program counter is not the faulting PC.                |
|  2  | `test_interrupt_priority` reports that the wrong interrupt source is taken when several are pending. |
|  3  | `test_csr_write_protect` reports that a `CSRRCI` targeting **MIE** does not clear the selected bit.  |

---

### Fix Requirements

* Make the CSR block pass all three tests without changing module interfaces or adding timing regressions elsewhere in the core.
* Behavioural goals:

  * **Trap PC capture** – `mepc` must hold the address of the instruction that triggered the trap.
  * **Interrupt priority** – External > Software > Timer, followed by synchronous exceptions, as required by the RISC-V spec.
  * **CSRRCI semantics** – `CSRRCI` must clear (not set) the targeted bit(s) in **MIE** and other CSRs.

Deliver an updated code that synthesizes cleanly and satisfies the test suite.
