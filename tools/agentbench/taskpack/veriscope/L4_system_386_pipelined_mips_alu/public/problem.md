# Problem 386: 5-Stage Pipelined ALU with Forwarding and Hazard Detection

**Level**: 4 (System Design)
**Category**: system

## Description

Design a 5-stage pipelined ALU that supports 7 operations with data forwarding and hazard detection. The pipeline stages are: Fetch (IF), Decode (ID), Execute (EX), Memory (MEM), and Write-Back (WB).

## Module Interface

```verilog
module pipelined_alu_5stage(
    input clk,
    input rst,
    input [2:0] opcode,
    input [15:0] rs,
    input [15:0] rt,
    input [3:0] shamt,
    output reg [15:0] result,
    output reg result_valid,
    output reg stall
);
```

## Specification

### Opcodes
- `3'b000` - ADD: result = rs + rt
- `3'b001` - SUB: result = rs - rt
- `3'b010` - AND: result = rs & rt
- `3'b011` - OR:  result = rs | rt
- `3'b100` - SLT: result = (rs < rt) ? 1 : 0 (unsigned comparison)
- `3'b101` - SLL: result = rs << shamt
- `3'b110` - SRL: result = rs >> shamt
- `3'b111` - NOP (no operation, pipeline bubble)

### Pipeline Stages
1. **IF (Stage 1)**: Register the inputs (opcode, rs, rt, shamt).
2. **ID (Stage 2)**: Decode opcode and detect data hazards. If the previous instruction's result feeds into the current instruction's operands (rs or rt matching the previous result), apply forwarding. Set `stall` high for one cycle if a forwarding path is not yet available (result still in EX stage).
3. **EX (Stage 3)**: Execute the ALU operation on (possibly forwarded) operands.
4. **MEM (Stage 4)**: Pass-through stage (no memory in this design), propagate result.
5. **WB (Stage 5)**: Output the final result on `result` and assert `result_valid`.

### Forwarding Logic
- The result from the MEM stage (stage 4) can be forwarded back to the EX stage (stage 3) inputs.
- Forwarding is detected by comparing a simple "result ready" flag propagated through the pipeline.

### Hazard Detection
- `stall` is asserted for 1 cycle when a true data dependency cannot be resolved by forwarding (i.e., the producing instruction is only in the EX stage when the consuming instruction needs the data in ID).

### Reset
- On `rst` high, all pipeline registers are cleared, `result` = 0, `result_valid` = 0, `stall` = 0.

### Timing
- All operations are synchronous to the rising edge of `clk`.
- `rst` is synchronous active-high.
- Normal pipeline latency is 5 clock cycles from input to `result_valid`.
- NOP instructions (opcode 3'b111) produce result = 0 and result_valid = 1 after pipeline latency.
