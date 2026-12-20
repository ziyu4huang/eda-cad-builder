# SPI Clock Generator

**Level**: 2 (Sequential Logic)
**Category**: clock_dividers

## Problem Description

Design a programmable SPI clock generator. The module divides the system clock by a configurable ratio of 2^(div+1), where div is a 3-bit input.

- div=0: divide by 2
- div=1: divide by 4
- div=2: divide by 8
- div=3: divide by 16
- div=4: divide by 32
- div=5: divide by 64
- div=6: divide by 128
- div=7: divide by 256

The sclk output toggles at half the desired period to produce a 50% duty cycle clock. When enable is deasserted, sclk is held low and the internal counter resets.

## Specifications

See config.yaml for port specifications.

## Notes

- Sequential circuit with clock/reset
- Use non-blocking assignments (<=) in clocked always blocks
- Follow standard synchronous design practices
- When enable transitions from 0 to 1, counting starts from 0
