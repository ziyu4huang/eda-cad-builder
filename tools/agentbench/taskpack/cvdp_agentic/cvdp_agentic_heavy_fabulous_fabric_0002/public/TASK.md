# Task: cvdp_agentic_heavy_fabulous_fabric_0002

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
The `fabric_config`, `fabric_spi_controller`, and `fabric_spi_receiver` blocks form a three-module pipeline that streams a configuration bitstream from an external SPI flash onto an FPGA-style fabric.
Two thin top-level wrappers integrate these blocks in master- and slave-mode systems:

1. **`fabric_spi_controller`** — Generates CPOL = 0 / CPHA = 0 SPI cycles, fetches 32-bit words from flash, and drives the `bitstream_data_o / bitstream_valid_o` channel.
2. **`fabric_config`** — Accepts the word stream, decodes headers, and writes row data and frame strobes into the fabric array.
3. **`fabric_spi_receiver`** — A slim shim that ties the two blocks together and forwards `busy`, `configured`, and `error` status to the top-level.
4. **`spi_cfg_top`** — Active-loader wrapper that instantiates **`fabric_spi_controller`** and **`fabric_config`**, exposing SPI-master pins and status signals.
5. **`top_fabric_spi_config`** — Passive-loader wrapper that instantiates **`fabric_spi_receiver`** and **`fabric_config`**, turning the FPGA into an SPI slave.

> **Source tree:**
>
> ```
> /code/rtl/fabric_spi_controller.sv
> /code/rtl/fabric_config.sv
> /code/rtl/fabric_spi_receiver.sv
> /code/rtl/spi_cfg_top.sv
> /code/rtl/top_fabric_spi_config.sv
> ```

---

### **In-Depth Test Description**

* **Busy-Signal Sanity**

  * *Goal:* `busy_o` must assert only while a transfer is truly in progress.
  * *Procedure:*

    1. Pulse `start_i`.
    2. Wait until the last `bitstream_valid_o` de-asserts.
    3. Observe `busy_o` for several extra cycles.
  * *Current Failure:* `busy_o` never de-asserts, hanging downstream firmware.

* **Configured-Flag Hand-Off**

  * *Goal:* `configured_o` should clear at the **start** of a new bit-stream and raise **after** the DESYNC word is received.
  * *Procedure:*

    1. Feed a minimal stream containing the header word `32'hFAB0_FAB1`.
    2. Later inject a word with `bit[20] = 1` (DESYNC flag).
    3. Monitor `configured_o` timing.
  * *Current Failure:* The flag rises on the header and clears on DESYNC, reversing the intended behavior.

* **SPI Data Integrity**

  * *Goal:* The SPI engine must forward real flash data, not a constant placeholder.
  * *Procedure:*

    1. Program flash with a walking-ones pattern.
    2. Capture every `bitstream_data_o` word while `bitstream_valid_o` is high.
    3. Compare against the reference pattern.
  * *Current Failure:* Each word returned is `32'hDEADBEEF`.

* **Synchronous Reset Behaviour**

  * *Goal:* After any asynchronous reset pulse, all FSMs must restart cleanly in their idle state.
  * *Procedure:*

    1. Begin a normal transfer.
    2. Assert `rst_ni` low for one clock mid-transaction, then release it.
    3. Verify all state outputs return to idle before resuming operation.
  * *Current Failure:* `fabric_spi_controller` resumes in an illegal state because its FSM ignores reset.

---

### **Bug Description**

1. **`fabric_spi_controller`**

   * `busy_o` is hard-wired high.
   * The FSM lacks a proper reset path, so it powers up in an unknown state.
   * `bitstream_data_o` is forced to a fixed constant (`32'hDEADBEEF`) instead of captured SPI data.

2. **`fabric_config`**

   * `configured_o` toggles opposite to specification (set on header, cleared on DESYNC).
   * Spurious frame-strobe activity occasionally appears when `busy_o` is stuck high.

---

### **Fix Requirements**

* Modify only the logic necessary to satisfy **all four** verification scenarios without changing public interfaces.
* Ensure `busy_o`, `configured_o`, and `bitstream_data_o` behave exactly as described in the test goals.
* Add a reliable reset path so every FSM enters `S_IDLE` when `rst_ni` is low.
* Preserve one-cycle throughput and existing parameterisation/style.

Produce corrected versions of **`fabric_spi_controller.sv`** and **`fabric_config.sv`** that pass the full regression suite.
