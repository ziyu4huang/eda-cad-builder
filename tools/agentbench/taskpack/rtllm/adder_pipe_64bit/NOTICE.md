# NOTICE(attribution)

- 來源:RTLLM(github.com/hkust-zhiyao/RTLLM @ `vendor/src/rtllm-fixture`,commit 見 PIN.txt;ASP-DAC 2024 "RTLLM: An Open-Source Benchmark for Design RTL Generation with Large Language Model"),
  題目 `Arithmetic/Adder/adder_pipe_64bit`。
- 授權:**MIT**(LICENSE 隨快取於 vendor/src/rtllm-fixture/)。
- 轉錄:public/design_description.txt = 官方原文;private/testbench.v = 官方原文(僅含文末逐題修正,若有);selftest/good = 官方 `verified_*.v` 參考解(公開),僅把頂層模組名正規化為描述的 Module name `adder_pipe_64bit`。
- 已記差異:官方 runner = vcs `-timescale=1ns/1ns` + 輸出含 Pass/pass;本轉錄 = iverilog + 成功字面 "Your Design Passed",private/ts.v 等義 -timescale(DUT 自帶 timescale 者照舊; DUT 無 timescale 時繼承前檔 = 官方預設 1ns/1ns)。官方 makefile 的 TEST_DESIGN 拼成 `adder_pip_64bit`(與描述 / TB 不符)— 以描述為準。
- 官方 Pass@k 以多次取樣計;本 harness 一次一筆(逐題 PASS/FAIL)。
- 轉錄修正(逐題表見 tools/make_rtllm_taskpack.sh 的 TB_FIXES / REF_TOP_RENAME,均有理由記錄、可重放):
  - 官方參考解頂層拼成 verified_adder_64bit(TB 例化名 = 描述名 adder_pipe_64bit);僅把頂層模組名改為描述名。
