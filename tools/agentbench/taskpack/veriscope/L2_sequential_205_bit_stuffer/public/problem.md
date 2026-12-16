# Problem 205: Mealy FSM: Bit Stuffer (Insert 0 After Five 1s)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Description

Design a bit-stuffing FSM used in protocols such as HDLC. The circuit monitors an incoming serial bit stream and inserts a `0` bit after every five consecutive `1` bits. During the cycle when a stuffed `0` is being output, the input bit is not consumed (the input is effectively stalled for that cycle).

## Module Interface

```verilog
module bit_stuffer(
    input clk, input rst, input data_in, input data_valid,
    output data_out, output out_valid, output stuffed
);
```

## Specification

**Inputs:**
- `clk`: 1-bit clock input
- `rst`: 1-bit synchronous reset (active high)
- `data_in`: 1-bit serial data input
- `data_valid`: 1-bit input indicating `data_in` is valid this cycle

**Outputs:**
- `data_out`: 1-bit serial data output
- `out_valid`: 1-bit output indicating `data_out` is valid this cycle
- `stuffed`: 1-bit output, high when the output is a stuffed `0` bit (input not consumed)

**Behavior:**
- On `posedge clk`:
  - If `rst` is high, reset the consecutive-ones counter and all outputs to 0.
  - If the counter has reached 5 (five consecutive 1s have been output), output a stuffed `0` bit: `data_out=0`, `out_valid=1`, `stuffed=1`. The input is not consumed this cycle (stalled). Reset the counter to 0.
  - Otherwise, if `data_valid` is high, output `data_in` on `data_out` with `out_valid=1` and `stuffed=0`. If `data_in` is 1, increment the counter. If `data_in` is 0, reset the counter to 0.
  - If `data_valid` is low and not stuffing, `out_valid=0`, `stuffed=0`.

## Notes

- This is a sequential circuit (uses clock and/or reset)
- Use non-blocking assignments (<=) in always @(posedge clk) blocks
- Follow standard synchronous design practices
- The stuffed bit is inserted transparently; the sender does not need to account for it
