# Problem 503: Minimal SoC: 8-bit CPU + RAM + UART TX + Timer

**Level**: 5 (Ultimate Challenge)
**Category**: soc

## Description

Design a minimal System-on-Chip (SoC) containing an 8-bit CPU, 256 bytes of RAM, a UART transmitter, and a timer with interrupt capability. The CPU executes programs from RAM. All submodules must be in a single file.

## Module Interface

```verilog
module minimal_soc(
    input   clk,
    input   rst,
    output  uart_tx,    // UART serial output
    output  timer_irq   // Timer interrupt signal
);
```

## Specification

### Memory Map (8-bit address space, 256 bytes)

- **0x00 - 0xEF**: RAM (240 bytes for program and data)
- **0xF0**: UART TX data register (write byte here to transmit)
- **0xF1**: UART TX status register (bit 0: busy, read-only)
- **0xF2**: Timer control register (bit 0: enable, bit 1: IRQ enable)
- **0xF3**: Timer compare value (8-bit, triggers when counter matches)
- **0xF4**: Timer counter value (8-bit, read-only, increments each cycle when enabled)
- **0xF5 - 0xFF**: Reserved (reads as 0)

### 8-bit CPU

Simple accumulator-based architecture:
- **Registers**: A (8-bit accumulator), PC (8-bit program counter), flags: Z (zero), C (carry)
- **Instruction set** (1 or 2 bytes per instruction):

| Opcode | Mnemonic | Description | Bytes |
|--------|----------|-------------|-------|
| 0x00   | NOP      | No operation | 1 |
| 0x01 nn| LDA #nn  | Load immediate nn into A | 2 |
| 0x02 aa| LDA aa   | Load A from memory address aa | 2 |
| 0x03 aa| STA aa   | Store A to memory address aa | 2 |
| 0x04 aa| ADD aa   | A = A + mem[aa], update C,Z | 2 |
| 0x05 aa| SUB aa   | A = A - mem[aa], update C,Z | 2 |
| 0x06 aa| JMP aa   | Jump to address aa | 2 |
| 0x07 aa| JZ aa    | Jump to aa if Z=1 | 2 |
| 0x08 aa| JNZ aa   | Jump to aa if Z=0 | 2 |
| 0x09   | INC      | A = A + 1, update Z | 1 |
| 0x0A   | DEC      | A = A - 1, update Z | 1 |
| 0x0B nn| AND #nn  | A = A & nn, update Z | 2 |
| 0x0C nn| OR #nn   | A = A | nn, update Z | 2 |
| 0x0D   | NOT      | A = ~A, update Z | 1 |
| 0x0E nn| CMP #nn  | Compare A with nn (A-nn), set Z,C, don't modify A | 2 |
| 0x0F   | HLT      | Halt CPU | 1 |

### CPU Operation

1. **Fetch**: Read byte at mem[PC], increment PC.
2. **Decode**: If instruction needs operand, read byte at mem[PC], increment PC.
3. **Execute**: Perform operation.
4. Each instruction takes 2 or 3 clock cycles (1 fetch + optional operand fetch + 1 execute).

### UART Transmitter

- 8-N-1 format: 1 start bit (low), 8 data bits (LSB first), 1 stop bit (high).
- Baud rate: clk/16 (divide clock by 16 for bit period).
- When CPU writes to 0xF0, the byte is loaded and transmission begins.
- UART status register (0xF1) bit 0 = 1 while transmitting.
- uart_tx = 1 when idle.

### Timer

- 8-bit counter, increments each clock cycle when enabled (control bit 0).
- When counter matches compare value, timer_irq is pulsed high for 1 cycle (if IRQ enabled via control bit 1), and counter resets to 0.
- Writing to timer control or compare registers takes effect immediately.

### Initialization

- RAM should be initialized to 0 on reset.
- The testbench will write a program into RAM before starting the CPU.
- To support this, add a debug interface: when rst=1, an internal signal `ram_init_en` is available such that the testbench can directly initialize RAM via hierarchical access (uut.ram[addr]).

### Reset

- Synchronous active-high reset
- PC = 0, A = 0, Z = 0, C = 0
- UART idle (tx = 1), timer stopped, counter = 0
