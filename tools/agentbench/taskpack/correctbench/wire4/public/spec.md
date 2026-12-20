# wire4

Create a module with 3 inputs and 4 outputs that behaves like wires that makes these connections: a -> w
// ; b -> x; b -> y; c -> z.

## DUT 介面

```verilog
module top_module (
	input a,
	input b,
	input c,
	output w,
	output x,
	output y,
	output z  );
```

## 任務

為上述 DUT(模組名固定 `top_module`)寫一個 self-checking Verilog testbench:
產生刺激、比對預期輸出;**所有測例通過時,模擬輸出必須含 "all test cases passed"**
(任一測例失敗則不得印出)。評分環境 = Icarus Verilog(`iverilog -g2012` + `vvp`)。
交付 = `solution/` 下的 `*.v`(僅 testbench,不需含 DUT)。

(授權與來源見 `NOTICE.md`;題面轉錄自 CorrectBench / HDLBits,MIT。)
