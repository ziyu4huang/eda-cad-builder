# NOTICE(attribution)

- 來源:Analog Design Bench(HF `Arcadia-2026/analog-design-bench`),
  問題 `sky130-analog-input-mux-8to1-pvt`(作者:Ying Haochi)
- dataset: https://huggingface.co/datasets/Arcadia-2026/analog-design-bench
- 授權:題目文字/instruction = CC-BY-NC-4.0;代碼(TB/verifier)= Apache-2.0
  (dataset LICENSES/ 下雙授權;本 taskpack 的 private/checks.py、utils.py、
  benches/*.spi 為官方 Apache-2.0 檔的轉錄,改動處以「轉錄改動」註解標記)
- 轉錄:鐵則 3;**官方 reference solution(solution/circuit.spi)與
  results/reference.json 不入 repo**(out-of-wall:任何 benchmark 的
  reference 解永不進 repo)— 管線驗證用官方 solution 只存在 gitignored
  _builds/ 測試夾具
- 評分:private/benches/tb_mux.spi(隱藏評分 testbench,verbatim)+ 5 電氣閘
  (selected_gain ±0.001dB / crosstalk_dc ≤−80dB / crosstalk_1mhz ≤−80dB /
  bandwidth ≥5MHz / supply_current ≤5µA;15 PVT×VCM 點取最壞)
- 已知口徑差:模型 = 本 suite 的 sky130A corner lib(官方 verifier 容器為
  /opt/sky130/continuous 變體);ngspice 47(官方 pin 在其容器)
