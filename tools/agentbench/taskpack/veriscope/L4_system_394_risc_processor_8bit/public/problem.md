# 8-bit RISC Processor

## Description
Design an 8-bit RISC processor with 8 general-purpose registers (R0-R7), an ALU, load/store memory interface, branching support, and a halt instruction. The processor uses a 16-bit instruction format and operates in a simple fetch-execute cycle (2 cycles per instruction: fetch then execute).

## Module Interface

```verilog
module risc_8bit (
    input clk,
    input rst,
    input [15:0] instr_in,
    input [7:0] data_in,
    output reg [7:0] pc,
    output reg [7:0] data_addr,
    output reg [7:0] data_out,
    output reg mem_we,
    output reg mem_re,
    output reg halted
);
```

## Instruction Format (16 bits)

| Bits    | Field    |
|---------|----------|
| [15:12] | Opcode   |
| [11:9]  | Rd (dest)|
| [8:6]   | Rs (src) |
| [5:0]   | Immediate/unused |

## Opcodes

| Opcode | Name  | Operation                  |
|--------|-------|----------------------------|
| 4'b0000 | NOP   | No operation               |
| 4'b0001 | LOADI | Rd = imm[5:0] (zero-extended to 8 bits) |
| 4'b0010 | ADD   | Rd = Rd + Rs               |
| 4'b0011 | SUB   | Rd = Rd - Rs               |
| 4'b0100 | AND   | Rd = Rd & Rs               |
| 4'b0101 | OR    | Rd = Rd | Rs               |
| 4'b0110 | XOR   | Rd = Rd ^ Rs               |
| 4'b0111 | LOAD  | Rd = mem[Rs + imm[5:0]], asserts mem_re, data_addr = Rs + imm |
| 4'b1000 | STORE | mem[Rs + imm[5:0]] = Rd, asserts mem_we, data_addr = Rs + imm, data_out = Rd |
| 4'b1001 | BEQ   | If Rd == 0, pc = pc + sign_ext(imm[5:0]) (relative branch) |
| 4'b1010 | BNE   | If Rd != 0, pc = pc + sign_ext(imm[5:0]) |
| 4'b1011 | SHL   | Rd = Rd << imm[2:0]        |
| 4'b1100 | SHR   | Rd = Rd >> imm[2:0]        |
| 4'b1111 | HALT  | Halt processor              |

## Behavior

- On reset, PC = 0, all registers = 0, halted = 0, mem_we = 0, mem_re = 0.
- The processor uses a 2-cycle fetch-execute model:
  - **Cycle 0 (FETCH)**: The current PC is output. The instruction at `instr_in` is captured. PC increments.
  - **Cycle 1 (EXECUTE)**: The captured instruction is decoded and executed. For LOAD, mem_re is asserted with data_addr set; the loaded data from data_in is written to Rd. For STORE, mem_we is asserted. For branches, if the condition is true, PC is updated with the branch target (PC + sign_extended_imm, where PC is the already-incremented value from fetch). mem_we and mem_re are only asserted during execute of STORE/LOAD respectively.
- When HALT is executed, `halted` goes high and the processor stops advancing.
- R0 is a normal register (not hardwired to zero).

## Notes

- Synthesizable Verilog-2005 RTL required.
- sign_ext(imm[5:0]) sign-extends bit 5 to create an 8-bit signed offset.
