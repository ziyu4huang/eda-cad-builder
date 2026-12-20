# NOTICE(attribution)

- 來源:RTLLM(github.com/hkust-zhiyao/RTLLM @ `vendor/src/rtllm-fixture`,commit 見 PIN.txt;ASP-DAC 2024 "RTLLM: An Open-Source Benchmark for Design RTL Generation with Large Language Model"),
  題目 `Miscellaneous/Signal generation/signal_generator`。
- 授權:**MIT**(LICENSE 隨快取於 vendor/src/rtllm-fixture/)。
- 轉錄:public/design_description.txt = 官方原文;private/testbench.v = 官方原文(僅含文末逐題修正,若有);selftest/good = 官方 `verified_*.v` 參考解(公開),僅把頂層模組名正規化為描述的 Module name `signal_generator`。
- 已記差異:官方 runner = vcs `-timescale=1ns/1ns` + 輸出含 Pass/pass;本轉錄 = iverilog + 成功字面 "Your Design Passed",private/ts.v 等義 -timescale(DUT 自帶 timescale 者照舊; DUT 無 timescale 時繼承前檔 = 官方預設 1ns/1ns)。
- 官方 Pass@k 以多次取樣計;本 harness 一次一筆(逐題 PASS/FAIL)。
- 轉錄修正(逐題表見 tools/make_rtllm_taskpack.sh 的 TB_FIXES / REF_TOP_RENAME,均有理由記錄、可重放):
  - TB 的 $readmemh 資料檔(tri_gen.txt)已內聯:官方 runner 在題目目錄內跑、相對路徑讀得到;本 verifier 沙箱無資料檔 → 轉錄時逐項寫成 mem[i] 賦值(語義等價)。
