# Task: cvdp_agentic_heavy_i2c_0007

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
You are working with a system that includes an I2C interface located at `/code/rtl/i2c_simple_interface.v`. Additionally, the system contains a Digital Signal Processing (DSP) unit that interfaces with memory components for data storage and retrieval. The DSP fetches data from memory, performs arithmetic operations, and writes the processed data back. The memory operates at a significantly higher clock frequency than the DSP, necessitating a synchronization mechanism to ensure reliable data transfer between these two domains. This will be achieved using an asynchronous FIFO. Please note that DSP and Memory design is not present in context, and should not impact the design of FIFO.

Task: Design an asynchronous FIFO based on the specifications provided below. 

## Overview
The provided Design implements an asynchronous FIFO (First-In, First-Out) memory, used for safely transferring data between two clock domains.

## Module Description

### Top-Level Module: `async_fifo` | File name: `async_fifo.v`

#### Parameters
- `p_data_width` (Default: 32)
- `p_addr_width` (Default: 16)

#### Ports
| Name          | Direction | Description                                  |
|---------------|-----------|----------------------------------------------|
| `i_wr_clk`    | Input     | Write domain clock                           |
| `i_wr_rst_n`  | Input     | Active low reset for write domain            |
| `i_wr_en`     | Input     | Write enable signal                          |
| `i_wr_data`   | Input     | Data input for writing to FIFO               |
| `o_fifo_full` | Output    | FIFO full indicator                          |
| `i_rd_clk`    | Input     | Read domain clock                            |
| `i_rd_rst_n`  | Input     | Active low reset for read domain             |
| `i_rd_en`     | Input     | Read enable signal                           |
| `o_rd_data`   | Output    | Data output read from FIFO                   |
| `o_fifo_empty`| Output    | FIFO empty indicator                         |

### Functional Description
The asynchronous FIFO safely transfers data between two clock domains using Gray code pointers to minimize metastability.

### Sub-Modules
Each submodule is implemented in its own Verilog file as follows:

| Module Name                  | File Name                       |
|-----------------------------|----------------------------------|
| `fifo_memory`               | `fifo_memory.v`                  |
| `read_to_write_pointer_sync`| `read_to_write_pointer_sync.v`   |
| `write_to_read_pointer_sync`| `write_to_read_pointer_sync.v`   |
| `wptr_full`                 | `wptr_full.v`                    |
| `rptr_empty`                | `rptr_empty.v`                   |

These modules are instantiated and integrated within the top-level `async_fifo.v` module.

#### 1. Module name: `fifo_memory`
- Implements dual-port memory for FIFO storage.
- Supports independent read and write clocks.

#### 2. Module name:  `read_to_write_pointer_sync` and `write_to_read_pointer_sync`
- Two-stage synchronizers that transfer pointers between clock domains.
- Converts pointers between binary and Gray coding to ensure safe synchronization.

#### 3. Module name: `wptr_full` (Write Pointer Manager)
- Manages the write pointer and generates the FIFO full condition.
- Checks write pointer against synchronized read pointer.

#### 4. Module name: `rptr_empty` (Read Pointer Manager)
- Manages the read pointer and generates the FIFO empty condition.
- Checks read pointer against synchronized write pointer.

## Pointer Encoding and Synchronization
- Uses Gray-coded pointers to synchronize addresses safely.
- Binary pointers are used internally for memory addressing.

## Reset Behavior
- Active low resets (`i_wr_rst_n`, `i_rd_rst_n`) clear pointers and flags.
- FIFO flags are reset to safe states (empty = 1, full = 0).

## FIFO Depth
- Determined by parameter `p_addr_width`: FIFO Depth = \(2^{p\_addr\_width}\).

## FIFO Flags
- **FIFO Full (`o_fifo_full`)**: Asserted when next write pointer equals read pointer (with inverted MSB).
- **FIFO Empty (`o_fifo_empty`)**: Asserted when next read pointer equals the synchronized write pointer.

## Operation Flow
- **Write Operation**:
  - Enabled when `i_wr_en` is high and FIFO is not full.
  - Writes data to memory and increments the write pointer.

- **Read Operation**:
  - Enabled when `i_rd_en` is high and FIFO is not empty.
  - Reads data from memory and increments the read pointer.

## Clock Domains
- **Write Domain**:
  - Driven by `i_wr_clk`.
  - Responsible for write pointer updates and FIFO full flag generation.

- **Read Domain**:
  - Driven by `i_rd_clk`.
  - Responsible for read pointer updates and FIFO empty flag generation.

## Design Considerations
- Metastability mitigation through two-stage synchronizers.
- Gray code pointer encoding reduces synchronization errors.
