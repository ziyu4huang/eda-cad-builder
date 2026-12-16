# Ethernet MAC Lite

## Description
Simplified Ethernet MAC (MII interface).

## Module Interface

```verilog
module eth_mac_lite (
    input clk,     input rst,     input [7:0] tx_data,     input tx_valid,     output tx_ready,     output [7:0] rx_data,     output rx_valid,     output [3:0] mii_tx,     input [3:0] mii_rx
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `tx_data`: input/8
- `tx_valid`: input/1
- `tx_ready`: output/1
- `rx_data`: output/8
- `rx_valid`: output/1
- `mii_tx`: output/4
- `mii_rx`: input/4

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
