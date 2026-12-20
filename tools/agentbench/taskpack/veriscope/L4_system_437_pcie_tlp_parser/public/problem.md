# Problem 437: PCIe TLP Header Parser

**Level**: 4 (System Design)
**Category**: system

## Description

Design a parser for PCIe Transaction Layer Packet (TLP) headers. The parser receives header DWORDs (32 bits) sequentially and extracts key fields. It supports both 3-DWORD and 4-DWORD header formats.

## Module Interface

```verilog
module tlp_parser(
    input clk,
    input rst,
    input [31:0] header_in,
    input header_valid,
    input [1:0] header_seq,
    output reg [4:0] tlp_type,
    output reg [9:0] length,
    output reg [15:0] requester_id,
    output reg [31:0] address,
    output reg parse_done
);
```

## Specification

### Header Input Protocol

Header DWORDs are presented one at a time via `header_in` when `header_valid` = 1. The `header_seq` signal indicates which DWORD is being presented:
- 2'b00: First DWORD (DW0)
- 2'b01: Second DWORD (DW1)
- 2'b10: Third DWORD (DW2)
- 2'b11: Fourth DWORD (DW3) - only present in 4-DW headers

The host must present DWORDs in order (DW0, DW1, DW2, and optionally DW3).

### TLP Header Format

#### DW0 (First DWORD)
| Bits | Field | Description |
|------|-------|-------------|
| [31] | Fmt bit 1 | Format bit 1 |
| [30] | Fmt bit 0 | Format bit 0 |
| [29] | Fmt bit 2 (has data) | 1 = TLP has data payload |
| [28:24] | Type[4:0] | TLP type field |
| [23:16] | Reserved | |
| [15:10] | Reserved | |
| [9:0] | Length[9:0] | Payload length in DWORDs (0 = 1024 DW) |

- `Fmt[1:0]` (bits [31:30]):
  - 2'b00: 3 DW header, no data
  - 2'b01: 4 DW header, no data
  - 2'b10: 3 DW header, with data
  - 2'b11: 4 DW header, with data

The parser uses Fmt[0] (bit 30) to determine if the header is 3-DW (bit30=0) or 4-DW (bit30=1).

#### DW1 (Second DWORD)
| Bits | Field | Description |
|------|-------|-------------|
| [31:16] | Requester ID | 16-bit requester identifier |
| [15:8] | Tag | Transaction tag (not extracted) |
| [7:0] | Last/First BE | Byte enables (not extracted) |

#### DW2 (Third DWORD) - for 3-DW headers
| Bits | Field | Description |
|------|-------|-------------|
| [31:2] | Address[31:2] | 32-bit address (lower 2 bits are 0) |
| [1:0] | Reserved | Always 0 |

For 3-DW headers, `address` = {DW2[31:2], 2'b00}.

#### DW3 (Fourth DWORD) - for 4-DW headers
For 4-DW headers:
- DW2 contains the upper 32 bits of a 64-bit address (ignored; we only extract lower 32 bits).
- DW3 contains the lower 32-bit address: `address` = {DW3[31:2], 2'b00}.

### Parse Operation

1. When DW0 arrives, extract `tlp_type` and `length`, and determine header format (3-DW or 4-DW).
2. When DW1 arrives, extract `requester_id`.
3. For 3-DW headers: when DW2 arrives, extract `address`, then assert `parse_done` for one cycle.
4. For 4-DW headers: when DW3 arrives, extract `address`, then assert `parse_done` for one cycle.

`parse_done` pulses high for exactly one clock cycle when all required DWORDs have been received and parsing is complete.

### Output Behavior

- Outputs hold their values from the most recent completed parse until the next parse begins (when a new DW0 is received).
- When a new DW0 arrives, `parse_done` is cleared, and output fields begin updating with new values.

### Reset

On reset: all outputs are 0, `parse_done` = 0.

## Timing

- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high reset.
