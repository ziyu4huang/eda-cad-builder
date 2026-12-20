# CAN Controller Basic

## Description
Basic CAN 2.0A controller.

## Module Interface

```verilog
module can_basic (
    input clk,     input rst,     input [10:0] tx_id,     input [63:0] tx_data,     input tx_start,     output can_tx,     input can_rx,     output [10:0] rx_id,     output [63:0] rx_data,     output rx_valid
);
```

## Port Specification

- `clk`: input/1
- `rst`: input/1
- `tx_id`: input/11
- `tx_data`: input/64
- `tx_start`: input/1
- `can_tx`: output/1
- `can_rx`: input/1
- `rx_id`: output/11
- `rx_data`: output/64
- `rx_valid`: output/1

## Functionality

Implement the functionality as described above.

## Test Cases

The testbench will verify your implementation with 100 test cases.

## Notes

- Synthesizable RTL required
- Follow standard Verilog coding practices
- Consider timing and area optimization
