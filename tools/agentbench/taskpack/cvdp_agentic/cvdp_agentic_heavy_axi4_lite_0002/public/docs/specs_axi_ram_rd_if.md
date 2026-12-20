# AXI RAM Read Interface (`axi_ram_rd_if`) Specification

## Overview

The `axi_ram_rd_if` module implements an **AXI4-compatible read channel interface** for accessing a memory-like device. It translates AXI read transactions into a simpler internal RAM read command/response interface. This module supports burst reads (INCR and FIXED types), configurable bus widths, optional user signals, and optional output pipelining.

---

## Parameters

| Name              | Default         | Description                                                   |
| ----------------- | --------------- | ------------------------------------------------------------- |
| `DATA_WIDTH`      | 32              | Width of the AXI data bus (must be a multiple of 8).          |
| `ADDR_WIDTH`      | 16              | Width of the AXI address bus.                                 |
| `STRB_WIDTH`      | DATA\_WIDTH / 8 | Width of write strobe and AXI word count.                     |
| `ID_WIDTH`        | 8               | Width of AXI transaction ID signals.                          |
| `ARUSER_ENABLE`   | 0               | Enable propagation of `aruser` signal.                        |
| `ARUSER_WIDTH`    | 1               | Width of `aruser` signal.                                     |
| `RUSER_ENABLE`    | 0               | Enable propagation of `ruser` signal.                         |
| `RUSER_WIDTH`     | 1               | Width of `ruser` signal.                                      |
| `PIPELINE_OUTPUT` | 0               | Enable an additional output pipeline stage on read data path. |

---

## Ports

### Clock and Reset

| Name  | Direction | Description                    |
| ----- | --------- | ------------------------------ |
| `clk` | Input     | Clock signal.                  |
| `rst` | Input     | Active-high synchronous reset. |

### AXI Read Address Channel (`AR`)

| Name             | Direction | Description                                       |
| ---------------- | --------- | ------------------------------------------------- |
| `s_axi_arid`     | Input     | Read transaction ID.                              |
| `s_axi_araddr`   | Input     | Read address.                                     |
| `s_axi_arlen`    | Input     | Burst length (number of data beats - 1).          |
| `s_axi_arsize`   | Input     | Size of each data beat (in bytes, as power of 2). |
| `s_axi_arburst`  | Input     | Burst type (e.g., FIXED = 2'b00, INCR = 2'b01).   |
| `s_axi_arlock`   | Input     | Lock type (typically unused).                     |
| `s_axi_arcache`  | Input     | Cache attributes.                                 |
| `s_axi_arprot`   | Input     | Protection type.                                  |
| `s_axi_arqos`    | Input     | Quality of service.                               |
| `s_axi_arregion` | Input     | Region identifier.                                |
| `s_axi_aruser`   | Input     | User-defined signal (width: `ARUSER_WIDTH`).      |
| `s_axi_arvalid`  | Input     | Read address valid.                               |
| `s_axi_arready`  | Output    | Read address accepted.                            |

### AXI Read Data Channel (`R`)

| Name           | Direction | Description                           |
| -------------- | --------- | ------------------------------------- |
| `s_axi_rid`    | Output    | Read ID tag.                          |
| `s_axi_rdata`  | Output    | Read data.                            |
| `s_axi_rresp`  | Output    | Read response (always `OKAY`, 2'b00). |
| `s_axi_rlast`  | Output    | Indicates last beat of the burst.     |
| `s_axi_ruser`  | Output    | User-defined read signal.             |
| `s_axi_rvalid` | Output    | Read data valid.                      |
| `s_axi_rready` | Input     | Master ready to accept read data.     |

### RAM Read Command Interface

| Name                | Direction | Description                     |
| ------------------- | --------- | ------------------------------- |
| `ram_rd_cmd_id`     | Output    | Read command ID.                |
| `ram_rd_cmd_addr`   | Output    | Read address.                   |
| `ram_rd_cmd_lock`   | Output    | Lock signal.                    |
| `ram_rd_cmd_cache`  | Output    | Cache attribute.                |
| `ram_rd_cmd_prot`   | Output    | Protection bits.                |
| `ram_rd_cmd_qos`    | Output    | QoS info.                       |
| `ram_rd_cmd_region` | Output    | Region info.                    |
| `ram_rd_cmd_auser`  | Output    | ARUSER propagated to memory.    |
| `ram_rd_cmd_en`     | Output    | Command valid.                  |
| `ram_rd_cmd_last`   | Output    | Last beat of the burst.         |
| `ram_rd_cmd_ready`  | Input     | Memory ready to accept command. |

### RAM Read Response Interface

| Name                | Direction | Description                              |
| ------------------- | --------- | ---------------------------------------- |
| `ram_rd_resp_id`    | Input     | Read response ID.                        |
| `ram_rd_resp_data`  | Input     | Read response data.                      |
| `ram_rd_resp_last`  | Input     | Read response last beat.                 |
| `ram_rd_resp_user`  | Input     | RUSER signal from memory.                |
| `ram_rd_resp_valid` | Input     | Response data valid.                     |
| `ram_rd_resp_ready` | Output    | Interface ready to accept response data. |

---

## Functional Description

* This module converts AXI read transactions into internal RAM command/response signals.
* Supports **INCR** and **FIXED** burst types.
* Enforces **word-aligned** accesses and validates address/data width configuration at runtime.
* A simple state machine controls burst progression.
* Optional pipeline register (`PIPELINE_OUTPUT`) buffers read data.

---

## Burst Handling

* When a read request is accepted (`arvalid` and `arready` handshake), the read command is registered and decomposed into multiple internal RAM read commands depending on the burst length and size.
* `ram_rd_cmd_en` is asserted when the next word should be read from the RAM.
* Response data is returned to the AXI interface with the same `ID`, `ruser`, and `rlast` flags managed accordingly.

---

## Design Notes

* Burst size (`arsize`) is capped at word size (`$clog2(STRB_WIDTH)`).
* Assertions ensure:

  * `DATA_WIDTH` is divisible by `STRB_WIDTH`.
  * `STRB_WIDTH` is a power of two.

---

## Limitations

* Write channel is not supported in this module.
* Response always returns `OKAY`; error responses are not handled.
* Only `FIXED` and `INCR` bursts are supported; `WRAP` is not implemented.
