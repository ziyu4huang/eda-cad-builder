# Task: cvdp_agentic_heavy_verilog_pcie_0061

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
The verification was executed using a dedicated testbench targeting the RTL implementation in `pcie_us_axi_dma_rd.v`. The top-level module under test is `pcie_us_axi_dma_rd`.

The test focused on the module's behavior when processing PCIe completion packets received on the `s_axis_rc_tdata` interface, particularly how the module determines that a read transaction has reached its final completion.

## Observations

- During testing, it was observed that certain read transactions did not trigger a completion indication as expected, despite apparently satisfying the requested payload. As a result, the descriptor remained active and the expected status outputs were never generated.

- According to the intended behavior, each time `s_axis_rc_tvalid` is asserted, the module must decode key fields from the completion packet presented on `s_axis_rc_tdata`. The first field to be extracted is the **lower address**, which occupies the twelve least significant bits of the incoming data. Immediately following this, the next four bits are used to determine the **error code** associated with the transaction. After that, the next twelve bits define the **payload byte count**, which indicates how many bytes of data are being delivered by the current completion.

- With these fields extracted, the module is expected to evaluate whether the data contained in the current completion packet is sufficient to fulfill the remainder of the read request. To do this, it must take into account both the payload size and any misalignment in the original address. This alignment is derived from the two least significant bits of the lower address. If the number of bytes received is greater than what remains in the request—after subtracting the offset caused by this misalignment—then the module should expect additional completions in order to fulfill the full transaction.

- On the other hand, if the number of bytes received is equal to or less than the remaining expected length (adjusted for address alignment), the current completion is to be treated as the final one. In this case, the module should internally mark the transaction as complete and proceed to raise the appropriate status output to signal the successful completion of the read descriptor.

- However, during testing, it was observed that the module sometimes failed to recognize the final completion when address misalignment was involved (error on output `o_final_cpl`). Even though the payload byte count matched the required length after adjusting for alignment, the logic incorrectly assumed that more completions would follow. This caused the descriptor to remain incomplete from the module’s perspective, stalling the transaction and preventing downstream logic from proceeding.

## Task

The RTL implementation in `pcie_us_axi_dma_rd.v` should be reviewed and corrected to ensure the finalization logic behaves correctly under all alignment conditions. In particular:

- The module must correctly interpret the fields from `s_axis_rc_tdata` whenever `s_axis_rc_tvalid` is asserted, ensuring that the lower address, error code, and payload byte count are properly decoded from their respective positions in the incoming data stream.

- The logic must correctly account for address misalignment when evaluating whether the received completion packet satisfies the remaining payload requirement for the descriptor.

- Once the condition for full completion is met, the module must reliably produce the expected status output to indicate that the read descriptor has been fully serviced.
