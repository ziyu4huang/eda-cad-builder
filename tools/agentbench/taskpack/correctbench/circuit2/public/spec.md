# circuit2

This is a combinational circuit. Read the simulation waveforms to determine what the circuit does, then implement it.

// time            a               b               c               d               q               
// 0ns             0               0               0               0               1               
// 5ns             0               0               0               0               1               
// 10ns            0               0               0               0               1               
// 15ns            0               0               0               0               1               
// 20ns            0               0               0               1               0               
// 25ns            0               0               1               0               0               
// 30ns            0               0               1               1               1               
// 35ns            0               1               0               0               0               
// 40ns            0               1               0               1               1               
// 45ns            0               1               1               0               1               
// 50ns            0               1               1               1               0               
// 55ns            1               0               0               0               0               
// 60ns            1               0               0               1               1               
// 65ns            1               0               1               0               1               
// 70ns            1               0               1               1               0               
// 75ns            1               1               0               0               1               
// 80ns            1               1               0               1               0               
// 85ns            1               1               1               0               0               
// 90ns            1               1               1               1               1

## DUT 介面

```verilog
module top_module (
	input a, 
	input b, 
	input c, 
	input d,
	output q
);
```

## 任務

為上述 DUT(模組名固定 `top_module`)寫一個 self-checking Verilog testbench:
產生刺激、比對預期輸出;**所有測例通過時,模擬輸出必須含 "all test cases passed"**
(任一測例失敗則不得印出)。評分環境 = Icarus Verilog(`iverilog -g2012` + `vvp`)。
交付 = `solution/` 下的 `*.v`(僅 testbench,不需含 DUT)。

(授權與來源見 `NOTICE.md`;題面轉錄自 CorrectBench / HDLBits,MIT。)
