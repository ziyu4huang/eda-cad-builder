# Task: cvdp_agentic_heavy_opene902_0059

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
The verification team has determined that our `cr_lsu_ctrl.v` RTL is failing major functional scenarios under simulation with the provided testbench (`tb_cr_lsu_ctrl.v`). The module neither correctly controls the LSU request state machine nor produces the expected handshake, stall, and exception signals as per the expected golden results.

When running `tb_cr_lsu_ctrl.v` (at `/code/smart_run/logical/verif/tb_cr_lsu_ctrl.v`), with the current buggy RTL in `/code/E902_RTL_FACTORY/gen_rtl/lsu/rtl/cr_lsu_ctrl.v`, the following behaviors are observed:

**1. Request Selection and Stall Signal Logic Faulty** :

**Expected**:
- The internal signal `lsu_sel_without_hready` should be asserted HIGH only when LSU execution data is selected (`iu_lsu_ex_data_sel` is HIGH), there is no misalignment (`dp_ctrl_misalign` is LOW), and no stall caused by bus unavailability (`iu_lsu_stall_without_hready` is LOW).

**Actual**:
- In the buggy RTL, `lsu_sel_without_hready` is incorrectly assigned using positive logic on `dp_ctrl_misalign` and `iu_lsu_stall_without_hready` HIGH , causing the LSU FSM to stall unnecessarily or fail to send proper request signals.

**2. Fast Retire Signal Incorrectly Driven**:

**Expected**:
- `lsu_fast_retire` should be asserted HIGH when unaligned split operations are disabled (`!unalign_xx_split_on`).

**Actual**:
- The buggy RTL asserts `lsu_fast_retire` directly equal to `unalign_xx_split_on`, inverting the intended condition and causing early or delayed retire behaviors.

**3. Incorrect Idle Signal Assignment**:

**Expected**:
- The `lsu_bmu_idle` should be deasserted (LOW) if there is an ongoing write-back load/store or the FSM is waiting for completion.

**Actual**:
- The `lsu_bmu_idle` is assigned to `iu_lsu_wb_ldst && lsu_trans_cmplt`, improperly indicating idle state during active transactions and causing downstream units to misinterpret LSU status.

**4. Buffer Reuse Signal Logic Reversed**:

**Expected**:
- The `ctrl_dp_ldst_info_buf_reuse` should be asserted HIGH when LSU is requesting with bus grant and is idle, or when waiting for data and the load/store completes without errors.

**Actual**:
- The buggy RTL negates all these signals (`!lsu_dbus_req` , `!bmu_lsu_grnt` , `!lsu_bmu_idle`, `!iu_lsu_wb_ldst`, `!lsu_trans_cmplt`), effectively disabling buffer reuse signaling, impacting load-store buffer performance and causing pipeline stalls.

**Your task**:
- Locate the buggy RTL at `/code/E902_RTL_FACTORY/gen_rtl/lsu/rtl/cr_lsu_ctrl.v`.
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected `cr_lsu_ctrl.v` in `/code/E902_RTL_FACTORY/gen_rtl/lsu/rtl`.
