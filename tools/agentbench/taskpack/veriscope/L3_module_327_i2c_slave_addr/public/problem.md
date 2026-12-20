# Problem 327: I2C Slave Address Decoder

**Level**: 3 (Module Design)
**Category**: communication

## Description

Design an I2C slave address decoder that detects start/stop conditions, receives the 7-bit address + R/W bit, and ACKs if the address matches.

## Module Interface

```verilog
module i2c_slave_addr(
    input clk,
    input rst,
    input scl,
    input sda_in,
    output reg sda_out,
    output reg sda_oe,
    input [6:0] slave_addr,
    output reg addr_match,
    output reg rw_bit
);
```

## Specification

### I2C Protocol Basics
- **Start condition**: SDA falls while SCL is high.
- **Stop condition**: SDA rises while SCL is high.
- Data is sampled on the rising edge of SCL. Data changes on the falling edge of SCL.
- After a start condition, 8 bits are clocked in: 7-bit address (MSB first) + 1 R/W bit (0=write, 1=read).
- After the 8th bit, the slave must ACK (pull SDA low) on the 9th SCL clock if the address matches.

### SDA Open-Drain Interface
- `sda_out`: The value the slave drives (0 to pull low, 1 to release).
- `sda_oe`: Output enable. When 1, the slave drives `sda_out` on the bus. When 0, the slave releases the bus (tri-state).
- The slave only drives SDA low for ACK. At all other times, `sda_oe` = 0.

### Behavior
1. Idle until a start condition is detected.
2. After start, shift in 8 bits (7 address + 1 R/W) on rising edges of SCL.
3. After 8 bits, compare received address with `slave_addr`.
4. If match: assert `addr_match` for one `clk` cycle, capture `rw_bit`, and ACK by driving SDA low during the 9th SCL cycle (`sda_oe` = 1, `sda_out` = 0).
5. If no match: NACK (keep `sda_oe` = 0), `addr_match` stays 0.
6. After ACK/NACK, return to listening for stop or repeated start.
7. On stop condition, return to idle.

### Clock Domain Crossing
- SCL and SDA are asynchronous to `clk`. Use double-flop synchronizers.
- Edge detection on synchronized signals for start/stop and SCL edges.

### Reset
- Synchronous active-high reset.
- On reset: `sda_out` = 1, `sda_oe` = 0, `addr_match` = 0, `rw_bit` = 0.

## Timing

- All outputs are synchronous to `clk`.
