# Bit Counting FSM (Serial)

**Level**: 2 (Sequential Logic)
**Category**: fsm

## Problem Description

Design a serial bit counter FSM. When start is asserted, the module loads an 8-bit data value and counts the number of 1-bits over 8 clock cycles by examining one bit at a time (LSB first, shifting right).

### States:
- **IDLE**: Waiting for start signal. done=0. When start=1, load data_in into a shift register, clear bit counter, and transition to COUNTING.
- **COUNTING**: Each cycle, add the LSB of the shift register to the count and shift right. After 8 bits are processed, transition to DONE.
- **DONE**: Assert done=1 for one cycle. count holds the final result. Return to IDLE.

### Timing:
- On start: data loaded (1 cycle in IDLE)
- 8 cycles in COUNTING state (processing bits 0-7)
- 1 cycle in DONE state (done=1)
- Total: 10 cycles from start to idle again

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
