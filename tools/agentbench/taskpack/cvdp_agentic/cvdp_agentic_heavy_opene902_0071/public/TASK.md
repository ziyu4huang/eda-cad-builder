# Task: cvdp_agentic_heavy_opene902_0071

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
The verification team has determined that the current RTL implementation of `cr_bmu_dbus_if.v` does not satisfy the required functional and control-flow correctness, as exercised by the provided testbench (`tb_cr_bmu_dbus_if.v`). Multiple logic and state assignment errors are present in the control, address decode, data valid, and access error handling paths. 

When running `tb_cr_bmu_dbus_if.v` (located at `/code/smart_run/logical/verif`) against the current buggy RTL `cr_bmu_dbus_if.v` at `/code/E902_RTL_FACTORY/gen_rtl/bmu/rtl`, the following incorrect behaviors are observed:

**1. Reset State for Cross-Bus FSM Is Incorrect**:
**Expected**:
- After reset (`cpurst_b` asserted LOW), `cross_cur_st[2:0]` should be initialized to 0 (`CIDLE`).

**Actual**:
- `cross_cur_st[2:0]` is incorrectly set to 1 (`SAHBL`) after reset(`cpurst_b` asserted LOW).

**2. BIU Access Deny Output Logic Is Inverted**:
**Expected**:
- When any of `pmp_bmu_dbus_acc_deny`, `lsu_bmu_sg_chk_fail`, or `lsu_bmu_store_error is asserted` HIGH,
`acc_deny` and consequently `bmu_biu_dbus_acc_deny` should be HIGH (1).

**Actual**:
- `acc_deny` is correctly 1, but `bmu_biu_dbus_acc_deny` is 0, showing output inversion.

**3. BIU System Bus Request (bmu_biu_dbus_req) Is Masked Incorrectly**:
**Expected**:
- With no IAHBL/DAHBL/TCIPIF hit and valid system bus access, `bmu_biu_dbus_req` should assert 1.

**Actual**:
- `bmu_biu_dbus_req` is incorrectly 0, even though all conditions for a system bus access are met.

**4. BMU LSU Data Valid Output Logic Is Buggy**:
**Expected**:
- When IAHBL data valid (`iahbl_bmu_dbus_data_vld`) is set HIGH, `bmu_lsu_data_vld` should be 1.

**Actual**:
- `bmu_lsu_data_vld` remains 0 even with valid IAHBL data.

**5. BMU LSU Access Error Output Logic Is Inverted**
**Expected**:
- When an access deny occurs (`acc_err_for_deny=1`), `bmu_lsu_acc_err` should also be 1.

**Actual**:
- `bmu_lsu_acc_err` is 0 even when `acc_err_for_deny` is 1.

**Your task**:

- Locate the buggy RTL at `/code/E902_RTL_FACTORY/gen_rtl/bmu/rtl/cr_bmu_dbus_if.v`
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected `cr_bmu_dbus_if.v` in `/code/E902_RTL_FACTORY/gen_rtl/bmu/rtl`.
