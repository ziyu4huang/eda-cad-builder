# Problem 342: 8-bit GPIO Controller

**Level**: 3 (Module Design)
**Category**: peripheral

## Description

Design an 8-bit GPIO (General Purpose Input/Output) controller with a direction register, data output register, input read, and interrupt status (edge detection on inputs).

## Module Interface

```verilog
module gpio_ctrl_8bit(
    input        clk,
    input        rst,
    input  [1:0] addr,
    input  [7:0] write_data,
    input        write_en,
    output reg [7:0] read_data,
    input  [7:0] gpio_in,
    output [7:0] gpio_out,
    output [7:0] gpio_oe
);
```

## Specification

### Register Map

| Address | Name      | R/W  | Description |
|---------|-----------|------|-------------|
| 0       | DATA      | R/W  | Output data register. Write sets output value. Read returns the current output register value. |
| 1       | DIR       | R/W  | Direction register. 1 = output, 0 = input. Controls `gpio_oe`. |
| 2       | INPUT     | R    | Input data register. Read returns the synchronized `gpio_in` value. Writing has no effect. |
| 3       | INT_STAT  | R/W1C | Interrupt status. Each bit is set when a rising edge is detected on the corresponding `gpio_in` bit. Writing a 1 to a bit clears that bit (write-1-to-clear). |

### Behavior

- **gpio_out**: Directly driven by the DATA register.
- **gpio_oe**: Directly driven by the DIR register. A 1 bit means the pin is configured as output.
- **Input synchronization**: `gpio_in` is synchronized through a 2-stage synchronizer (two flip-flop stages) before being used for reads and edge detection.
- **Edge detection**: Rising edge detection is performed on the synchronized input. When a bit transitions from 0 to 1, the corresponding bit in the INT_STAT register is set. It remains set until cleared by writing a 1 to that bit.
- **read_data**: Combinationally driven based on `addr`:
  - addr=0: DATA register
  - addr=1: DIR register
  - addr=2: Synchronized gpio_in
  - addr=3: INT_STAT register
- On reset (`rst` high), DATA, DIR, and INT_STAT are cleared to 0. `read_data` is 0.

## Timing

- All register writes and edge detection are synchronous to the rising edge of `clk`.
- `read_data` is combinational (available in the same cycle as the address).
- `rst` is a synchronous active-high reset.
