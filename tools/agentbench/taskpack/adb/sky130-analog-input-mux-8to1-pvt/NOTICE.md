# NOTICE(attribution)

- 來源:Analog Design Bench(HF `Arcadia-2026/analog-design-bench`),
  問題 `sky130-analog-input-mux-8to1-pvt`(作者:Ying Haochi)
- dataset: https://huggingface.co/datasets/Arcadia-2026/analog-design-bench
- 授權:題目文字/instruction = CC-BY-NC-4.0;代碼(TB/verifier)= Apache-2.0
  (dataset LICENSES/ 下雙授權;本 taskpack 的 private/checks.py、utils.py、
  benches/*.spi 為官方 Apache-2.0 檔的轉錄,改動處以「轉錄改動」註解標記)
- 轉錄:鐵則 3。**官方 solution 的定位**:本 dataset 的 `solution/` 是**公開
  交付物**(CC-BY-NC-4.0,上游未抽掉)— 與 CVDP 的「官方抽空 reference」不同,
  不在 out-of-wall 之列;取其一份作 `selftest/good/circuit.spi`(verify 閘的
  正向控制,attribution 同上)。`results/reference.json`(官方量測值)不入
  repo;CVDP 式「官方抽空的 reference」仍適用 out-of-wall(見帳本 §5)
- 評分:private/benches/tb_mux.spi(隱藏評分 testbench,verbatim)+ 5 電氣閘
  (selected_gain ±0.001dB / crosstalk_dc ≤−80dB / crosstalk_1mhz ≤−80dB /
  bandwidth ≥5MHz / supply_current ≤5µA;15 PVT×VCM 點取最壞)
- 模型口徑:本 suite 的 sky130A `libs.tech/combined/continuous/sky130.lib.spice`
  (= 官方 verifier 的 /opt/sky130/continuous 同族連續模型,來自同一 PDK 樹);
  ngspice 47(官方 pin 在其容器)。官方解 QA 逐閘全過(數字見各題首輪 QA)。
