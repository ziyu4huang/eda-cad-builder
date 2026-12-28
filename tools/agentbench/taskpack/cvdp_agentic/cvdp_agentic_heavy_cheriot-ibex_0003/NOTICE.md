# NOTICE(attribution)

- 來源:NVIDIA CVDP benchmark dataset(v1.1.0),問題 `cvdp_agentic_heavy_cheriot-ibex_0003`(categories: cid016,hard)
- 分集:`cvdp_v1.1.0_agentic_heavy_code_generation_no_commercial.jsonl`(來源快取 vendor/src/cvdp-fixture/;sha256 見 tools/agentbench/cvdp_agentic_pins.json)
- dataset: https://huggingface.co/datasets/nvidia/cvdp-benchmark-dataset
- 授權:題目文字與起始檔(context)= CC BY 4.0;testbench / harness 代碼 = Apache-2.0
  (vendor/src/cvdp-fixture/LICENSE、NOTICE 為上游全文快取)
- heavy context:git bundle `vendor/external/bench-cvdp-heavy/cvdp_v1.1.0_agentic_heavy_code_generation_public/cvdp_agentic_heavy_ext_cheriot-ibex.bundle`(external submodule) @ commit `a7236105d696172e61aa00f6220e5a782bdf4be8`(bundle sha256 `42dec742704825e14b68bbe9a0e461cca9ed001cb88a8d00ec2f113ce48701aa`;上游 manifest 的 sanitized context commit)
- public/ = 該 commit 樹的工作區還原(去 `external/` 前綴)10 檔:harness 編譯閉包 + 題目修改檔 + prompt 點名路徑 + 授權檔;逐檔來源見 private/cvdp_agentic.meta.json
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
  - harness 的 `import aes` import 在原始碼中從未使用、模組亦未隨 harness 釋出 → verifier 於沙箱 /src 放空模組墊片(已記差異)
  - 官方 .env 的 service sanity 的 COVERAGE=False 為假值(官方 runner 以 == "True" 判定 = 不收覆蓋率);cocotb 2.0.1 對任何非空值都要求 coverage 模組 → verifier 於沙箱不設此變數(已記差異)
  - harness 的 Dockerfile(內容只有 `FROM __OSS_SIM_IMAGE__` + 註解)與 `__pycache__` 條目不轉錄
