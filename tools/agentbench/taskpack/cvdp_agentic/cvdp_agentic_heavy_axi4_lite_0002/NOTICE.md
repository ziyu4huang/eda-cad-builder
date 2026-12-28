# NOTICE(attribution)

- 來源:NVIDIA CVDP benchmark dataset(v1.1.0),問題 `cvdp_agentic_heavy_axi4_lite_0002`(categories: cid003,hard)
- 分集:`cvdp_v1.1.0_agentic_heavy_code_generation_no_commercial.jsonl`(來源快取 vendor/src/cvdp-fixture/;sha256 見 tools/agentbench/cvdp_agentic_pins.json)
- dataset: https://huggingface.co/datasets/nvidia/cvdp-benchmark-dataset
- 授權:題目文字與起始檔(context)= CC BY 4.0;testbench / harness 代碼 = Apache-2.0
  (vendor/src/cvdp-fixture/LICENSE、NOTICE 為上游全文快取)
- 衍生來源(上游 NOTICE 原文):

  ```
  # cvdp_agentic_heavy_axi4_lite

  Originally from https://github.com/alexforencich/verilog-axi
  MIT License
  ```

- heavy context:git bundle `vendor/external/bench-cvdp-heavy/cvdp_v1.1.0_agentic_heavy_code_generation_public/cvdp_agentic_heavy_axi4_lite.bundle`(external submodule) @ commit `832bf4703a89879f7844832e0fb245c17050d49b`(bundle sha256 `a55aa65c6bc9c1e7e45d4e474d740027dc694537e49d06819c6edac1ff253dc3`;上游 manifest 的 sanitized context commit)
- public/ = 該 commit 樹的工作區還原(去 `external/` 前綴)5 檔:harness 編譯閉包 + 題目修改檔 + prompt 點名路徑 + 授權檔;逐檔來源見 private/cvdp_agentic.meta.json
- 轉錄:tools/make_cvdp_agentic_taskpack.sh(鐵則 3 決定性轉錄;`--check` byte 對照)
- **上游未釋出參考解**(patch 欄的值全是空字串):本題沒有「官方解必 PASS」正控。已做的
  初步驗證是負控(證據見收錄報告):每個 service 的官方 runner 都在離線工具鏈
  (cocotb 2.0.1 variant × icarus / verilator)被實際執行,且起始狀態 / 空交付必 FAIL。
  起始狀態多在編譯或首批測試即失敗 → TB 的全部測試路徑、以及正確設計下會 PASS,都未經驗證。
- 評分:官方 docker-compose 的 1 個 service 全過才算 PASS(逐 service 一條 verifier 條目;首個 FAIL 即停)。
- 已記差異(官方 harness 在容器內跑;本轉錄在沙箱內跑,官方檔案位元組不動):
  - 容器路徑 → 沙箱路徑:/code = public 起始檔 + solution 疊合;/src = private/harness/src;
    .env 與 python 字串字面值內的 /code /src /rundir /tmp 於執行期改寫
  - pytest 改走 `python -m pytest`(variant 無 console script);`sh -c` / `bash -lc` 包裝拆開直接執行
  - 官方未設 working_dir 的 service 以 /code/rundir(agentic)或 /rundir(heavy)代
  - context 樹為上游 sanitize 佈局(repo 在 external/ 下、工作區目錄為空);官方 harness 與 prompt 以 /code/<repo 相對路徑> 引用 → 轉錄去 external/ 前綴還原工作區路徑(已記差異)
  - prompt 點名 `rtl/axi_ram_wr_rd_if.sv`;context 樹內為 `rtl/axi_ram_wr_rd_if.v`(上游檔名不一致,已記差異)
  - prompt 點名 `docs/spec_axi_ram_rd_if.md`;context 樹內為 `docs/specs_axi_ram_rd_if.md`(上游檔名不一致,已記差異)
  - prompt 點名 `rtl/axi_ram_wr_rd_if.sv`;起始檔內為 `rtl/axi_ram_wr_rd_if.v`(上游檔名不一致,已記差異)
  - prompt 點名 `docs/spec_axi_ram_rd_if.md`;起始檔內為 `docs/specs_axi_ram_rd_if.md`(上游檔名不一致,已記差異)
  - harness 的 Dockerfile(內容只有 `FROM __OSS_SIM_IMAGE__` + 註解)與 `__pycache__` 條目不轉錄
