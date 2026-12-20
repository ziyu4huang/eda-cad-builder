# Problem 219: Valid/Ready Data Latch with Acknowledge

**Level**: 2 (Sequential Logic)
**Category**: sequential_logic

## Description

Design a handshake protocol latch that captures incoming data using a valid/ready handshake and releases it upon receiving an acknowledge signal.

## Module Interface

```verilog
module valid_ready_latch(
    input clk, input rst, input [7:0] data_in, input valid_in, input ack,
    output [7:0] data_out, output valid_out, output ready
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in[7:0]`: 8-bit input data
- `valid_in`: 1-bit input indicating data is valid and available
- `ack`: 1-bit acknowledge signal from downstream consumer

**Outputs:**
- `data_out[7:0]`: 8-bit latched output data
- `valid_out`: 1-bit output indicating data is being held and is valid
- `ready`: 1-bit output indicating the latch is ready to accept new data

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, `ready` is set to 1, `valid_out` is set to 0, and `data_out` is cleared to 0.
  - When `ready` is high and `valid_in` is high (handshake): capture `data_in` into `data_out`, set `valid_out` to 1, and set `ready` to 0.
  - When `valid_out` is high and `ack` is high (acknowledge): release data by setting `valid_out` to 0 and `ready` to 1. `data_out` holds its previous value (or can be cleared).
  - If neither handshake nor acknowledge condition is met, all outputs hold their current values.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- The latch can only hold one data item at a time
- `ack` is ignored when `valid_out` is 0
- `valid_in` is ignored when `ready` is 0
- Follow standard synchronous design practices
