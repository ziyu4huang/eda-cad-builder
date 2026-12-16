# Problem 405: Instruction Scoreboard Unit

**Level**: 4 (System Design)
**Category**: processor

## Description

Design a 4-entry instruction scoreboard that tracks register dependencies for out-of-order execution. The scoreboard maintains a "busy" bit for each of 8 registers (r0-r7). When an instruction issues, its destination register is marked busy. When an instruction completes, its destination register is marked free. The scoreboard detects read-after-write (RAW) hazards.

## Module Interface

```verilog
module scoreboard_4(
    input        clk,
    input        rst,
    input        issue_en,       // request to issue an instruction
    input  [2:0] issue_rd,       // destination register of issuing instruction
    input  [2:0] issue_rs1,      // source register 1
    input  [2:0] issue_rs2,      // source register 2
    input  [2:0] complete_rd,    // destination register of completing instruction
    input        complete_en,    // instruction completion signal
    output       can_issue,      // 1 if instruction can issue (no hazards)
    output       stall_rs1,      // 1 if rs1 has RAW hazard
    output       stall_rs2       // 1 if rs2 has RAW hazard
);
```

## Specification

### Register Busy Table
- 8-bit vector `busy[7:0]`, one bit per register (r0-r7)
- Register 0 (r0) is hardwired to never be busy (always reads as 0)
- On reset, all busy bits are cleared

### Issue Logic (combinational outputs)
- `stall_rs1` = `busy[issue_rs1]` (source 1 depends on an in-flight instruction)
- `stall_rs2` = `busy[issue_rs2]` (source 2 depends on an in-flight instruction)
- `can_issue` = `~stall_rs1 & ~stall_rs2 & ~busy[issue_rd]` (no hazards and rd not busy)
- Note: if issue_rd is 0, the busy[0] check is always false since r0 is never marked busy

### State Updates (posedge clk)
- If `issue_en` and `can_issue`: mark `busy[issue_rd]` = 1 (unless rd==0)
- If `complete_en`: mark `busy[complete_rd]` = 0
- Both can happen simultaneously: if completing and issuing affect the same register, the completion clears it and the issue re-sets it in the same cycle (issue takes priority for same register)
- If `issue_en` but `~can_issue`: instruction is stalled, no state change for issue

### Simultaneous Issue and Complete
- If `complete_en` and `issue_en` target the same rd AND can_issue is true: the register stays busy (issue wins)
- If `complete_en` clears a source dependency, the effect is visible next cycle

### Reset
- Synchronous active-high reset
- All busy bits cleared
