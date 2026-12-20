# NOTICE(attribution)

- 來源:VeriScope 公開 dataset(Dataverse doi:10.7910/DVN/IZOTLO;
  repo github.com/zwpride/VeriScope;NeurIPS 2026 D&B),bundle `L5_ultimate/501_riscv_multicore_soc`
  (problem Dual-Core Out-of-Order RISC-V SoC with Cache Coherence and Virtual Memory)
- 授權:benchmark bundles(problem.md / config.yaml / testbench.v)=
  **CC BY 4.0**(dataset LICENSE.md;保留歸因即得轉散)。reference.v 官方
  抽空(不入任何發布)→ 本 pack 無 held-out 內容;第三方來源原文亦不在
  dataset 預設發布內。
- 轉錄:鐵則 3,tools/make_veriscope_taskpack.sh 決定性產生。評分面 =
  官方 **weight_functional=0.4** 的功能面(self-checking TB → "TEST PASSED",
  sim-iverilog verifier 機判);官方的 waveform 審查 / synthesis / resource
  權重面(LLM 評審為主)不在本轉錄評分 — 功能權重 < 1.0 的題,分數可對照
  官方 = comparable: partial(見 task.yaml)。
- 來源快取:vendor/src/veriscope-fixture/(audit 對 *-fixture 免 MANIFEST)。
