# Task: cvdp_agentic_heavy_verilog_pcie_0028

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
# DMA Immediate Descriptor Support – RTL Extension Requirements

This task involves modifying the RTL file `example_core.v` to support immediate-mode DMA write descriptors. This feature allows the software to issue DMA descriptors that contain data directly within the descriptor structure, enabling short write operations without referencing external memory.

## Interface Additions

### New Parameters

- `DMA_IMM_ENABLE` (default: `0`)  
  Enables the immediate-mode descriptor feature when set to `1`.

- `DMA_IMM_WIDTH` (default: `32`)  
  Specifies the bit-width of the immediate value that can be transmitted as part of a write descriptor. Supported values include 16 and 32.

### New Output Ports

- `m_axis_dma_write_desc_imm`  
  Transmits the immediate value when the feature is enabled. This signal shares the path used for the RAM address field.

- `m_axis_dma_write_desc_imm_en`  
  Indicates that the descriptor carries an immediate value instead of a RAM address.

These outputs are part of the write descriptor channel and are synchronized with all existing fields such as `valid`, `tag`, `addr`, and `len`.

## Internal Logic

A new local parameter must be introduced:

- `RAM_ADDR_IMM_WIDTH`  
  This parameter determines the internal width for storing either a RAM address or an immediate value. It must be assigned as the larger of `RAM_ADDR_WIDTH` and `DMA_IMM_WIDTH` if immediate mode is enabled, otherwise it must default to `RAM_ADDR_WIDTH`.

All internal registers and logic that previously stored or referenced the RAM address must be updated to use this combined width, and must carry either address or immediate data depending on the control flag.

## AXI-Lite Integration

A new control bit must be added to the AXI-Lite register interface to allow software to specify whether the descriptor is in immediate mode. The integration includes:

- Writing to bit 16 of register at address `0x0214` to set the immediate enable flag
- Reading bit 16 of register at address `0x0218` to observe the current state

The immediate value is written to register `0x0208` and the transfer length to `0x0210`. The descriptor is triggered via a write to `0x0214`.

The `imm_en` flag must only affect single write descriptors and must be forcibly cleared during block transfer operations.

## Reset and Initialization

All logic added to support immediate mode must be explicitly initialized to zero on reset. This includes:

- The flag indicating whether the immediate mode is enabled
- The value container used for either the address or the immediate data

This prevents undefined descriptor behavior after reset.
