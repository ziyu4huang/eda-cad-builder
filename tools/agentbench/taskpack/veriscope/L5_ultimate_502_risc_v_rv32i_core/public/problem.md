# Problem 502: 5-Stage Pipelined RV32IM CPU

**Level**: 5 (Ultimate Challenge)
**Category**: cpu

## Description

Design a **5-stage pipelined RISC-V RV32IM processor** supporting the full RV32I base integer instruction set plus the M (multiply/divide) extension. The pipeline must handle data hazards via forwarding, load-use stalls, and branch flushes.

## Module Interface

```verilog
module rv32i_core(
    input             clk,
    input             rst,
    input  [31:0]     instr_in,    // Instruction from instruction memory
    input  [31:0]     data_in,     // Data from data memory (combinational read)
    output [31:0]     pc,          // Program counter (instruction address)
    output [31:0]     data_addr,   // Data memory address
    output [31:0]     data_out,    // Data to write to data memory
    output            mem_we,      // Data memory write enable
    output            mem_re,      // Data memory read enable
    output            halted       // Core halted (EBREAK instruction)
);
```

## Pipeline Architecture

### 5 Stages
1. **IF** (Instruction Fetch): Read instruction at PC from `instr_in`
2. **ID** (Instruction Decode): Decode instruction, read register file
3. **EX** (Execute): ALU operation, branch resolution, forwarding
4. **MEM** (Memory Access): Load/store via `data_addr`/`data_in`/`data_out`
5. **WB** (Write Back): Write result to register file

### Hazard Handling
- **Data forwarding**: EX→EX and MEM→EX paths for RAW hazards
- **Load-use stall**: Insert 1-cycle bubble when a load result is used immediately
- **Branch flush**: Flush IF/ID stage on taken branches/jumps (resolve in EX)
- **Register file**: WB writes must be visible to subsequent reads

## Full RV32I Instruction Set (37 instructions)

### R-type (opcode 0110011)
ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND

### I-type ALU (opcode 0010011)
ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI

### U-type
- LUI (opcode 0110111): rd = imm << 12
- AUIPC (opcode 0010111): rd = PC + (imm << 12)

### Load (opcode 0000011)
LB, LH, LW, LBU, LHU (byte/half/word, signed/unsigned)

### Store (opcode 0100011)
SB, SH, SW (byte/half/word)

### Branch (opcode 1100011)
BEQ, BNE, BLT, BGE, BLTU, BGEU

### Jump
- JAL (opcode 1101111): rd = PC+4, PC += imm
- JALR (opcode 1100111): rd = PC+4, PC = (rs1+imm) & ~1

### System
- EBREAK (32'h00100073): Halt the CPU

## M Extension (opcode 0110011, funct7 = 0000001)

MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU

### Division special cases (per RISC-V spec):
- Division by zero: DIV returns -1, DIVU returns MAX_UINT, REM returns dividend
- Signed overflow (INT_MIN / -1): DIV returns INT_MIN, REM returns 0

## Memory Interface
- Combinational memory assumed (same-cycle read)
- Byte-addressable data memory with aligned word access
- SB/SH: replicate byte/half across `data_out`, testbench handles byte masking
- LB/LBU/LH/LHU: extract and sign/zero-extend from word-aligned `data_in`

## Register File
- 32 registers, x0 hardwired to 0
- Writes at WB stage on rising clock edge

## Reset
- Synchronous active-high
- PC = 0, all registers = 0, pipeline flushed

## Test Coverage (71 checks)
- All R-type operations
- All I-type ALU operations
- LUI, AUIPC
- All load/store variants (LB, LH, LW, LBU, LHU, SB, SH, SW)
- All branch types (BEQ, BNE, BLT, BGE, BLTU, BGEU)
- JAL, JALR
- MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU
- Forwarding: EX→EX chain, MEM→EX, WB→next
- Load-use hazard with stall
- Branch taken/not-taken
- x0 hardwired
- Edge cases: divide by zero, signed overflow
- Complex programs: loop sum, factorial, fibonacci, bubble sort
