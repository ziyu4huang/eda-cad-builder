# reduction

Parity checking is often used as a simple method of detecting errors when transmitting data through an imperfect channel. Create a circuit that will compute a parity bit for a 8-bit byte (which will add a 9th bit to the byte). We will use "even" parity, where the parity bit is just the XOR of all 8 data bits.

## DUT 介面

```verilog
module top_module (
	input [7:0] in,
	output parity
);
```

## 任務

為上述 DUT(模組名固定 `top_module`)寫一個 self-checking Verilog testbench:
產生刺激、比對預期輸出;**所有測例通過時,模擬輸出必須含 "all test cases passed"**
(任一測例失敗則不得印出)。評分環境 = Icarus Verilog(`iverilog -g2012` + `vvp`)。
交付 = `solution/` 下的 `*.v`(僅 testbench,不需含 DUT)。

(授權與來源見 `NOTICE.md`;題面轉錄自 CorrectBench / HDLBits,MIT。)
