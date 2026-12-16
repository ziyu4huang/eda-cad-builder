# Problem 404: GShare Branch Predictor

**Level**: 4 (System Design)
**Category**: processor

## Description

Design a GShare branch predictor with a 16-entry Pattern History Table (PHT). The predictor uses a 4-bit Global History Register (GHR) XORed with lower bits of the PC to index the PHT. Each PHT entry is a 2-bit saturating counter.

## Module Interface

```verilog
module gshare_predictor(
    input        clk,
    input        rst,
    input  [7:0] pc,             // PC for prediction (combinational lookup)
    output       predict_taken,  // prediction output (combinational)
    input        actual_taken,   // actual branch outcome for update
    input        update_en,      // enable PHT update
    input  [7:0] update_pc,      // PC of branch being updated
    output       mispredict      // high when update shows misprediction
);
```

## Specification

### Global History Register (GHR)
- 4-bit shift register, initialized to 0 on reset
- Shifts left on every `update_en`, inserting `actual_taken` at LSB
- The GHR represents the outcome of the last 4 branches

### Pattern History Table (PHT)
- 16 entries, each a 2-bit saturating counter (0-3)
- All entries initialized to 2'b01 (weakly not-taken) on reset
- Index = GHR[3:0] XOR pc[3:0] (for prediction) or GHR XOR update_pc[3:0] (for update)

### Prediction (combinational)
- PHT index = GHR XOR pc[3:0]
- `predict_taken` = PHT[index][1] (MSB of 2-bit counter: 2 or 3 means taken)

### Update (on posedge clk when update_en=1)
- PHT index = GHR XOR update_pc[3:0] (using GHR value BEFORE this cycle's shift)
- If `actual_taken`: increment counter (saturate at 3)
- If not `actual_taken`: decrement counter (saturate at 0)
- GHR shifts: GHR = {GHR[2:0], actual_taken}

### Mispredict Detection
- `mispredict` = `update_en` AND (prediction from update_pc differs from actual_taken)
- This is combinational: checks PHT[GHR ^ update_pc[3:0]][1] vs actual_taken

### Reset
- Synchronous active-high reset
- GHR = 0, all PHT entries = 2'b01
