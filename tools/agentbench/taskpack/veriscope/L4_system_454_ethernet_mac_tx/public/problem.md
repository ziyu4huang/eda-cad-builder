# Problem 454: Simplified Ethernet MAC Transmitter

**Level**: 4 (System Design)
**Category**: networking

## Description

Design a simplified Ethernet MAC transmitter that takes payload bytes from a user interface and outputs a properly framed Ethernet packet on a GMII-like interface, including preamble, SFD, minimum-size padding, and CRC-32 FCS.

## Module Interface

```verilog
module eth_mac_tx(
    input             clk,
    input             rst,
    input  [7:0]      tx_data,     // Payload byte input
    input             tx_valid,    // Payload valid
    input             tx_last,     // Last byte of payload
    output            tx_ready,    // Ready to accept payload
    output [7:0]      gmii_txd,    // GMII transmit data
    output            gmii_tx_en   // GMII transmit enable
);
```

## Specification

### Frame Format (output order on gmii_txd)

1. **Preamble**: 7 bytes of 0x55
2. **SFD (Start Frame Delimiter)**: 1 byte of 0xD5
3. **Payload**: User data bytes (from tx_data/tx_valid/tx_last)
4. **Padding**: If payload is less than 46 bytes, pad with 0x00 to reach 46 bytes
5. **FCS**: 4 bytes of CRC-32 (transmitted LSByte first, each byte bit-reversed)

### CRC-32 Computation

- Polynomial: 0x04C11DB7 (standard Ethernet CRC-32)
- Initial value: 0xFFFFFFFF
- Process each payload/padding byte (MSB first within each byte)
- Final CRC is complemented (inverted)
- Transmit CRC bytes: crc[7:0], crc[15:8], crc[23:16], crc[31:24], where each byte is bit-reversed

### Simplified CRC

For this problem, use the following simplified CRC-32 approach (byte-at-a-time):

```
Initialize crc = 32'hFFFFFFFF
For each data byte D[7:0]:
    for bit = 7 downto 0:
        if (crc[31] ^ D[bit])
            crc = (crc << 1) ^ 32'h04C11DB7
        else
            crc = crc << 1
Final: crc = ~crc
```

### Operation

1. In IDLE state, `tx_ready=1`. When `tx_valid=1`, latch the first byte and begin frame transmission.
2. Output preamble (7x 0x55) and SFD (0xD5) on gmii_txd with gmii_tx_en=1.
3. During preamble/SFD, do NOT accept new data (tx_ready=0).
4. After SFD, output payload bytes. Assert tx_ready=1 to request next byte.
5. When tx_last is received, finish payload, add padding if needed, then append FCS.
6. After FCS, return to IDLE.

### Reset

- Synchronous active-high reset
- All outputs to 0, state to IDLE
