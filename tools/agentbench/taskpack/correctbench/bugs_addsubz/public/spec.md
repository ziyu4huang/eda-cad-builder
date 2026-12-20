# bugs_addsubz

The following adder-subtractor with zero flag doesn't work. Fix the bug(s).

// synthesis verilog_input_version verilog_2001
// module top_module ( 
//     input do_sub,
//     input [7:0] a,
//     input [7:0] b,
//     output reg [7:0] out,
//     output reg result_is_zero
// );//

//     always @(*) begin
//         case (do_sub)
//           0: out = a+b;
//           1: out = a-b;
//         endcase

//         if (~out)
//             result_is_zero = 1;
//     end

// endmodule

## DUT 介面

```verilog
module top_module (
	input do_sub,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out,
	output reg result_is_zero
);
```

## 任務

為上述 DUT(模組名固定 `top_module`)寫一個 self-checking Verilog testbench:
產生刺激、比對預期輸出;**所有測例通過時,模擬輸出必須含 "all test cases passed"**
(任一測例失敗則不得印出)。評分環境 = Icarus Verilog(`iverilog -g2012` + `vvp`)。
交付 = `solution/` 下的 `*.v`(僅 testbench,不需含 DUT)。

(授權與來源見 `NOTICE.md`;題面轉錄自 CorrectBench / HDLBits,MIT。)
