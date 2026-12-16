# Problem 345: 16-bit RISC Instruction Decoder

**Level**: 3 (Module Design)
**Category**: processor

## Description

Design a combinational instruction decoder for a simple 16-bit RISC instruction set architecture. The decoder extracts fields from the instruction word and generates control signals.

## Module Interface

```verilog
module instr_decoder_16(
    input  [15:0] instr,
    output [3:0]  opcode,
    output [2:0]  rd,
    output [2:0]  rs1,
    output [2:0]  rs2,
    output [5:0]  imm,
    output        reg_write,
    output        mem_read,
    output        mem_write,
    output        branch,
    output [2:0]  alu_op
);
```

## Instruction Format

The 16-bit instruction has two formats:

### R-type (Register-Register):
```
[15:12] opcode  [11:9] rd  [8:6] rs1  [5:3] rs2  [2:0] func
```
- `func` field selects the specific ALU operation (maps to `alu_op`).

### I-type (Immediate):
```
[15:12] opcode  [11:9] rd  [8:6] rs1  [5:0] imm
```
- `imm` is a 6-bit immediate value.

## Instruction Set

| Opcode | Mnemonic | Type  | Description         | reg_write | mem_read | mem_write | branch | alu_op |
|--------|----------|-------|---------------------|-----------|----------|-----------|--------|--------|
| 0000   | ADD      | R     | rd = rs1 + rs2      | 1         | 0        | 0         | 0      | func[2:0] |
| 0001   | SUB      | R     | rd = rs1 - rs2      | 1         | 0        | 0         | 0      | func[2:0] |
| 0010   | AND      | R     | rd = rs1 & rs2      | 1         | 0        | 0         | 0      | func[2:0] |
| 0011   | OR       | R     | rd = rs1 \| rs2     | 1         | 0        | 0         | 0      | func[2:0] |
| 0100   | XOR      | R     | rd = rs1 ^ rs2      | 1         | 0        | 0         | 0      | func[2:0] |
| 0101   | SLT      | R     | rd = (rs1 < rs2)    | 1         | 0        | 0         | 0      | func[2:0] |
| 0110   | ADDI     | I     | rd = rs1 + imm      | 1         | 0        | 0         | 0      | 000    |
| 0111   | ANDI     | I     | rd = rs1 & imm      | 1         | 0        | 0         | 0      | 010    |
| 1000   | LW       | I     | rd = mem[rs1+imm]   | 1         | 1        | 0         | 0      | 000    |
| 1001   | SW       | I     | mem[rs1+imm] = rd   | 0         | 0        | 1         | 0      | 000    |
| 1010   | BEQ      | I     | if(rs1==rd) PC+=imm | 0         | 0        | 0         | 1      | 001    |
| 1011   | BNE      | I     | if(rs1!=rd) PC+=imm | 0         | 0        | 0         | 1      | 001    |
| 1100   | LUI      | I     | rd = imm << 6       | 1         | 0        | 0         | 0      | 011    |
| 1101   | SLTI     | I     | rd = (rs1 < imm)    | 1         | 0        | 0         | 0      | 101    |
| 1110   | SLL      | R     | rd = rs1 << rs2     | 1         | 0        | 0         | 0      | func[2:0] |
| 1111   | NOP      | -     | No operation        | 0         | 0        | 0         | 0      | 000    |

## Field Extraction

- **opcode**: Always `instr[15:12]`.
- **rd**: Always `instr[11:9]`.
- **rs1**: Always `instr[8:6]`.
- **rs2**: `instr[5:3]` (R-type only; for I-type, output 0).
- **imm**: `instr[5:0]` (I-type only; for R-type, output 0).
- **alu_op**: For R-type instructions, `alu_op = instr[2:0]` (the func field). For I-type instructions, `alu_op` is as specified in the table above.

## Notes

- This is a purely combinational circuit.
- For R-type instructions, `imm` output should be 0.
- For I-type instructions, `rs2` output should be 0.
- NOP produces all control signals as 0.
