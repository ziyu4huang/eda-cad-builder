# NOTICE(attribution)

- 來源:**HLS-Eval**(github.com/sharc-lab/hls-eval @ commit `abb96f8b94d4adfd8e583d4af5c66fa99fabddf0`,見 `vendor/src/hls-eval-fixture/PIN.txt`;ICLAD 2025 "HLS-Eval: A Benchmark and Framework for Evaluating LLMs on High-Level Synthesis Design Tasks", arXiv 2504.12268),題目 `llm4pqc_benchmarks/falcon_sampler`。
- **上游專案授權:AGPL-3.0**(LICENSE 隨快取於 vendor/src/hls-eval-fixture/)。本題收錄的檔案中,kernel_description.md、*_tb 的轉錄取用、hls_eval_config.toml 的收錄判準屬 HLS-Eval 專案內容 = AGPL-3.0;本 repo 以「原樣轉錄 + 本 NOTICE + LICENSE 隨快取提供完整原文」方式分發,符合 AGPL-3.0 的再分發義務(提供原始碼、保留授權與出處聲明)。本 repo 工具鏈程式碼不與其連結/合併,不構成衍生作品;
agent 依題目產生的輸出(HDL/C 實作)不是 AGPL 資料的衍生物。
- 題目資料(設計原始碼/測試向量)的上游條款:**dilithium_ntt / kyber_ntt = Round 3 public-domain/CC0 或 Apache-2.0;falcon_* = MIT notice 保留(Falcon 官方 impl 條款)**。
- 轉錄:public/kernel_description.md = 官方原文;private/ = 官方 TB、標頭與 tb_data 資料檔原文(僅按 tb_data 清單挑選,不改內容);selftest/good = 官方參考 kernel `falcon_sampler.c`(原樣)。
- 判準差異(已記):官方評分用 Vitis HLS c-sim 執行同一組 C/C++ 檔;本轉錄用 stage/系統 C/C++ 編譯器編譯執行同一組檔、判 run rc(exit_code 語義)。與 Vitis 相關的 latency/資源/pragma QoR 面不在本題範圍(工具鏈缺口 = 商用 HLS)。
