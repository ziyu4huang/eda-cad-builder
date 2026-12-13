# NOTICE(attribution)

- 來源:Analog Design Bench(HF `Arcadia-2026/analog-design-bench`),
  問題 `sky130-ahuja-compensated-two-stage-load-range-pvt`(作者:Ahuja 式
  補償兩級 OTA 貢獻題;詳 dataset tasks.jsonl 的 authors 欄)
- dataset: https://huggingface.co/datasets/Arcadia-2026/analog-design-bench
- 授權:題目文字/instruction = CC-BY-NC-4.0;代碼(TB/verifier)= Apache-2.0
  (private/checks.py、utils.py、benches/*.spi 為官方 Apache-2.0 檔的轉錄,
  改動處以「轉錄改動」註解標記)
- 轉錄:鐵則 3;官方 solution 公開交付物 → 一份取作
  `selftest/good/circuit.spi`(verify 閘正向控制);`results/reference.json`
  (官方量測值)不入 repo
- 評分:4 階 fail-fast 閘(nominal 20pF → 20pF PVT 矩陣 → 63pF guard + 200pF
  PVT + load-range 穩定度 → 200pF 安定)+ 5 電氣閘(open-loop gain ≥58dB /
  UGB ≥6.5MHz / PM ≥60° ×2 / offset ≤6mV / power ≤2mW / 安定 ≤2µs+6mV)
- 模型口徑:本 suite 的 sky130A `libs.tech/combined/continuous/sky130.lib.spice`
  (= 官方 verifier 的 /opt/sky130/continuous 同族連續模型,來自同一 PDK 樹;
  超寬裝置 w=128µm 需連續模型,binned lib 查無箱);ngspice 47(官方 pin 在其
  容器)。官方解 QA = 8/8 電氣閘全過
