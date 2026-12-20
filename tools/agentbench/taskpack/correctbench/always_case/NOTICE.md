# CorrectBench — always_case

- 來源:AutoBench/CorrectBench(commit a2dcd36097b9416fd48dece8c2801401425dfcd1,master;快取 `vendor/src/correctbench-fixture/`,pin 記錄見該目錄 `PIN.txt`)
- 授權:**MIT**(上游 repo LICENSE 本體;本題資料轉錄自 `data/HDLBits/`,沿用 MIT)
- 論文:CorrectBench:Automatic Testbench Generation with Functional Self-Correction using LLMs for HDL Design(arXiv 2411.08510,DATE 2025)

## 題面與評分

題面(`public/spec.md`)= 上游 task 的 `description` + DUT `header`(上游以 spec 為唯一輸入;
DUT 模組名固定 `top_module`)。agent 交付 = self-checking Verilog testbench(`solution/*.v`),
契約照上游 prompt:設計正確時輸出必含 "all test cases passed"(大小寫不敏感三變體,
照上游 `TC_PASS_CHECK_LIST_TB_GEN`)。

評分(全離線、iverilog 機判;語義照上游 `autoline/TB4_eval.py`):

1. **Eval1**:交付 TB + golden DUT(上游 `module_code`,HDLBits 已知正解)編譯 + 模擬,
   輸出含通過字串 → 否則 FAIL。
2. **Eval2**:逐 mutant(`private/mutants/`,上游 `HDLBits_data_mutants.jsonl`)交付 TB
   判決必須與 golden TB 判決一致(上游 `mutant_pass = (TBgolden_pass == TBgen_pass)`;
   golden TB 判準 = `Mismatches: 0 in `,上游 `TC_PASS_CHECK_LIST_TB_GOLDEN`)。
   交付 TB 在 golden TB 抓到的 mutant 上放行 → FAIL(退化 TB 過不了這關)。

上游對編譯不過的 mutant 兩側皆 fail(等效 no-op);此類 mutant 轉錄時剔除並記錄如下,
語義不變。上游 sim timeout = 120s/sim;本 pack 30s/sim(實測 golden 解單 sim wall 遠低於此,
證據見產生器報告)。golden TB 原文含 `$dumpvars` → 模擬落 `wave.vcd` 於 run dir(上游
`clean_wave_vcd` 同款行為;judge 收尾清除)。

## 本題轉錄差異(上游原文 → 本 pack)

- private/golden_dut.v = 上游 `module_code` 原文逐字。
- private/golden_tb.v = 上游 `testbench` 逐字 + 一處 TB_FIX:`$dumpvars(... tb_mismatch ...)`
  的 initial 在 `wire tb_mismatch` 宣告之前,iverilog 13 elaboration 綁不到(Unable to bind
  `tb_mismatch` in `tb`)→ 兩行 wire 宣告移到該 initial 前(SV 語義等價;golden DUT 重跑
  判決不變)。上游自述用「支援 1800-2012 的最新 iverilog」,此為版本差異已記錄。
- 剔除的 mutant(上游等效 no-op,見上):mutant#7(endmodule 數非 1(形態不明;上游語義下等效 no-op,剔除))
- selftest/good_tb.v = golden TB + 判決 banner(`stats1.errors == 0` 時補印通過字串);
  動態自檢驗證:golden DUT 必 PASS、golden TB 抓到的 mutant 必不 PASS。
- selftest/stub_tb.v / stub_broken_tb.v = 負控(退化 TB / 語法壞 TB),判決層必判 FAIL。
- 上游 sim 判準字串、mutant 一致性語義逐字照抄;未採用上游 Eval2b(GPT 生成的 RTL 參考,
  需 LLM 呼叫、非離線機判面)。
