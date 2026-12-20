# NOTICE(attribution)

- 來源:VerilogEval(github.com/NVlabs/verilog-eval @ `c498220d0a52248f8e3fdffe279075215bde2da6`,commit 見 PIN.txt;Ning et al. 2023 "VerilogEval: Evaluating Large Language Models for Verilog Code Generation", ICCAD 2023 程式碼補全版同 repo),題目 `dataset_code-complete-iccad2023/Prob063_review2015_shiftcount`。
- 授權:**MIT**(LICENSE 隨快取於 vendor/src/verilogeval-fixture;已核對本體 "Copyright (c) 2023-2024 NVIDIA Research Projects")。
- 轉錄:public/ 與 private/ref.sv = 上游原文;private/test.sv 僅做 iverilog 前向引用修平(`wire tb_match/tb_mismatch` 宣告搬到 module tb 後,原行留 `// [vev-hoist]` 註記;官方跑 VCS 無此限,模組層 wire 宣告語義與位置無關);selftest/good = 官方 `_ref.sv` 的 RefModule → TopModule 全詞改寫(= 正控交付)。
- 判準差異已記:官方 Pass@k 多次取樣 + VCS/iverilog 叢集跑;本 harness = iverilog 單發逐題 PASS/FAIL,判準字面同官方 sv-iv-analyze(Mismatches: 0)。`define OK/INCORRECT 宏上游定義未使用,機判不依賴。
