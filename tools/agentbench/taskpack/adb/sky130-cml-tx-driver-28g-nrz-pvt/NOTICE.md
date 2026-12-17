# NOTICE(attribution)

- 來源:Analog Design Bench(HF `Arcadia-2026/analog-design-bench` @ `fde04406e104`,
 題 `sky130-cml-tx-driver-28g-nrz-pvt`;repo github.com/Arcadia-1/analog-design-bench)。
- 授權:**benchmark 內容 = CC-BY-NC-4.0**(題目文字、testbench、參考電路);
  **軟體 = Apache-2.0**(verify.py、utils.py、check_circuit.py)。上游明示:
  商業使用 benchmark 內容需另行取得書面許可 — 本 family 不適合進商用部署面。
- 轉錄(鐵則 3):`tools/make_adb_taskpack.sh` + `tools/agentbench/adb_transcribe.py`
  決定性產生;private/ = 官方 verifier image 內容(tests/Dockerfile COPY 行為準),
  只改寫容器路徑 — Python 2 處(AST 定位,行尾「轉錄改動」)、gate.sh 8 處;
  bench 原文替換鍵/正則 needle 1 處保留原文。逐檔改寫數:
    `ac_analysis.py`:改寫 0 / needle 0 / 來源 sha256 `da35650f679b8427…`
    `prbs7_analysis.py`:改寫 0 / needle 0 / 來源 sha256 `93dad4e4049ff184…`
    `sensitivity_analysis.py`:改寫 0 / needle 0 / 來源 sha256 `ec85f9965ba32422…`
    `utils.py`:改寫 1 / needle 0 / 來源 sha256 `8f9909aa283429e1…`
    `verify.py`:改寫 1 / needle 1 / 來源 sha256 `c3a06e967f5a2eac…`
- 官方結構閘 `check_circuit.py`(+ `sky130_pdk_subcircuits.txt`)= base image
  `ghcr.io/arcadia-1/analog-arena-sky130-tools@sha256:668783dd8cbcd5ebce5264785803ce73a9466e79dbe4c98cdf4566348a33437a`
  的 `/opt/analog-arena/` 原文,置於 `tools/agentbench/verifiers/adb/`(Apache-2.0,未改);
  `public/opt-analog-arena/`(指南 + checker + subckt 白名單)同出自該 image ≡ 官方 agent 容器可見面。
- 評分口徑 = 官方:solved ⇔ `tests_passed == tests_total`(reward.json);`partial` 僅診斷。
  官方 `solution/` 為公開交付物 → 取為 `selftest/good/circuit.spi`(產生器正控);
  `results/reference.json`(官方量測值)不入 repo。
- 已記差異:PDK 模型 = 本 suite sky130A `libs.tech/combined/continuous`(與官方
  /opt/sky130/continuous 同族連續模型);ngspice = 本 suite 版(官方 pin 在容器內)。
