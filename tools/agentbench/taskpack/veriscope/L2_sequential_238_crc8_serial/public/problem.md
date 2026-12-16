# Problem 238: 8-bit CRC Calculator (CRC-8)

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a serial CRC-8 calculator using the polynomial x^8 + x^2 + x + 1 (standard CRC-8, polynomial value 0x07). The circuit processes one bit per clock cycle and maintains a running CRC value.

## Module Interface

```verilog
module crc8_serial(
    input clk, input rst, input data_in, input data_valid, input init,
    output [7:0] crc
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in`: 1-bit serial data input (MSB first)
- `data_valid`: 1-bit signal indicating data_in contains valid data
- `init`: 1-bit signal to initialize CRC register to 0xFF

**Outputs:**
- `crc[7:0]`: 8-bit current CRC value

**Behavior:**
- On `posedge clk`:
  - If `rst`: crc <= 8'hFF
  - Else if `init`: crc <= 8'hFF (re-initialize without full reset)
  - Else if `data_valid`: process one bit of data through the CRC
- CRC computation per bit (polynomial 0x07):
  ```
  feedback = crc[7] ^ data_in
  crc_next = {crc[6:0], 1'b0} ^ (feedback ? 8'h07 : 8'h00)
  ```
- When neither init nor data_valid is active, the CRC register holds its value.
- Data is fed MSB first (bit 7 of a byte first, then bit 6, etc.)

**Example:**
- After init (crc=0xFF), feeding byte 0x00 MSB-first (8 zero bits) yields CRC = 0xF3
- After init (crc=0xFF), feeding byte 0xFF MSB-first (8 one bits) yields CRC = 0x00

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The polynomial 0x07 means XOR with 0x07 when the feedback bit is 1
- Follow standard synchronous design practices
