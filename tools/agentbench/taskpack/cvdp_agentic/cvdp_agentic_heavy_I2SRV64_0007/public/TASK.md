# Task: cvdp_agentic_heavy_I2SRV64_0007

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
The verification team has determined that the current RTL implementation of `simple_arbiter.v` fails to meet protocol, data path, and arbitration requirements, as exercised by the provided testbench (`tb_simple_arbiter.v`). The arbitration logic, response signaling, data routing, and abort handling exhibit multiple correctness violations, resulting in persistent mismatches between module outputs and the testbench golden expectations.

When running `tb_simple_arbiter.v` (at `/code/Hardware_Source_Files/rtl/verif/tb_simple_arbiter.v`) with the current buggy RTL `simple_arbiter.v` located at `/code/Hardware_Source_Files/rtl/generic`, the following incorrect behaviors are observed:

**1. Response Completion Signaling (`InRespX_Done`, `X = 0 , 1 , 2(Port Numbers)`) is Inverted**:
**Expected**:
When a request is completed (i.e., `OutResp_Done` asserted HIGH for an active request), the corresponding `InRespX_Done` output is set to 1 for that port, and remains 0 for all others. 
- `InResp0_Done = 1` , `InResp1_Done = 0` , `InResp2_Done = 0`  (for Port 0 request)
- `InResp0_Done = 0` , `InResp1_Done = 1` ,  `InResp2_Done = 0`  (for Port 1 request)
- `InResp0_Done = 0` ,  `InResp1_Done = 0` ,  `InResp2_Done = 1`  (for Port 2 request)

**Actual** :
The `InRespX_Done` outputs are inverted: the port whose request completes sees `InRespX_Done=0` instead of 1, while the other ports are incorrectly set to 1.
- `InResp0_Done = 0` ,  `InResp1_Done = 1` ,  `InResp2_Done = 1`  (for Port 0 request)
- `InResp0_Done = 1` ,  `InResp1_Done = 0` ,  `InResp2_Done = 1`  (for Port 1 request)
- `InResp0_Done = 1` ,  `InResp1_Done = 1` ,  `InResp2_Done = 0`  (for Port 2 request)

**2. Response Data Routing is Broken (`InRespX_Data`,`X = 0 , 1 , 2(Port Numbers)`)**:
**Expected**:
- `InRespX_Data` must be set to the data returned by the target (`OutResp_Data`) only for the port whose request is being served. All other ports should be zero.

**Actual**:
- The buggy RTL always sets all `InRespX_Data` outputs to zero, even when a response is available, causing the requesting port never to see the returned data.

**3. OutReq_Abort Signal Mishandled**:
**Expected**:
- When an input port asserts its Abort signal during its active request, the corresponding `OutReq_Abort` must propagate this abort condition to the target (i.e., `OutReq_Abort=1` when the active input port's `InReqX_Abort=1`,`X = 0 , 1 , 2(Port Numbers)`).

**Actual**:
- The buggy RTL sets `OutReq_Abort` to 0 during all tests, regardless of the input Abort signal, so abort requests are never honored.

**Your task**:

- Locate the buggy RTL at `/code/Hardware_Source_Files/rtl/generic/simple_arbiter.v`.
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected `simple_arbiter.v` in `/code/Hardware_Source_Files/rtl/generic`.
