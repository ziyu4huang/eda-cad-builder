# Benchmark 候選清單 — offline 打包目標(2026-12-20 調研)

> 目的:離線自含工作台的 agent benchmark 擴充 — 來源 = arXiv 論文 + GitHub 高星專案,
> 照 [.agents/skills/eda-bench-collect/](../.agents/skills/eda-bench-collect/) 動線收錄
> (授權閘 → 來源快取 pin → 決定性轉錄 → 兩平台雙向自檢 → 拒收留痕)。
> 本檔 = 候選盤點 + 授權初判 + upstream 追新清單;收錄執行進 `docs/todo.md` §G。
> 星數/license = 2026-12-20 GitHub API 實測,收錄時以當下 repo 為準。

## 1. 現況與兩個立刻的追新案例

已收錄:CVDP 268、VeriScope 501、ADB 50/50、RTLLM 48;快照未轉錄:AnalogLayoutWorld、
ICLayout-Bench、PDAgent PlaceReasoner 16 題。

| 上游 | 我們 | 上游現況 | 動作 |
|---|---|---|---|
| **RTLLM** (hkust-zhiyao, MIT, 248★) | 40 題(v1.x) | **v2.1**(2026-08):50 題 + 分類 + TB/描述修正 | **追新**:40→50,v2.1 修正重錄 |
| **CVDP** (NVlabs, Apache-2.0, 277★) | 268 題 | **v1.2.2**(活躍,2026-12 push);HF dataset v1.1.0;被 Si2 LLM Benchmarking Coalition 採用 | **追新**:對照上游全集,擴收 + 基建對齊 | **2026-12-20 分集判定**(v1.1.0 共 7 個分集):已收 nonagentic_code_generation_no_commercial(302 → 268);**2026-12-20 已擴收 = `cvdp_agentic` 162 題**(agentic 91/92 + heavy 71/75;官方 harness 用開源模擬器;heavy 另 1 題因 repo bundle 超過 200 MB 不收);**不收** = commercial 三個分集(官方 harness 指定 `xrun`,離線無商用工具;nonagentic 187 / agentic 68 / heavy 25)、nonagentic_code_comprehension(123;無 harness,純問答)。⚠ **上游未釋出任何參考解**(agentic 的 `patch`、各分集的 `response` 全空)→ 全系列都做不了「官方解必 PASS」正控,驗證深度 = 初步驗證(harness 可跑 + 起始 / 空交付必 FAIL)|

## 2. 候選清單(授權初判;⚠ = 收錄前必細查授權條款)

### 2.1 建議收錄(license 綠燈 + 補我們沒有的面)

| 候選 | stars | license | 面 | 為什麼收 |
|---|---|---|---|---|
| **VerilogEval** (NVlabs) | 505 | **MIT**(2026-12-20 已驗:LICENSE 檔實質 MIT,API NOASSERTION 誤報) | RTL gen(module/spec-to-RTL) | RTL gen 事實標準;與 RTLLM/CVDP 互補 |
| **RTL-Repo** (AUCOHL) | 35 | Apache-2.0 | ⚠ **評估後不收**(2026-12-20):單行 next-line 補全,零功能驗證,只比文字相似度 |
| **CorrectBench** (AutoBench) | 45 | MIT | testbench 生成互評 | verification 生成面 + 既有 harness 好接 |
| **FVEval** (NVlabs) | 47 | **Apache-2.0**(2026-12-20 已驗:SPDX 標頭在檔內) | formal property 推理 | 我們有 sby — formal 面離線可跑 |
| **HLS-Eval** (sharc-lab) | 30 | AGPL-3.0(全文 vendor 可合規,標注出處) 面 | **HLS**(C→RTL,94 題) | 我們有完整 XLS/verilator 面,HLS 面空白;**2026-12-20 已收 15 題**(僅 exit_code 面;QoR 面需 Vitis 不收)|
| **FloorSet** (IntelLabs) | 122 | Apache-2.0(archived=停更,靜態資料無妨) 面 | **floorplan 資料** | **2026-12-20 已收 11 題**(FloorSet-Lite validation;ICCAD 2026 contest 語義機判)|
| **OpenRTLSet** (UIUC-ChenLab) | 15 | Apache-2.0 | ⚠ **評估後不收**(2026-12-20):是訓練資料集,非評測 benchmark — 無規格 / 無 TB / 無參考解,逐樣本混 GPL v3 |
| **razavi-bench** (Arcadia-1) | 120 | ⚠ 自訂分層條款 | analog reasoning | analog 面 + 高星;**評估後不收**(2026-12-20):LICENSE §3 明文禁止再分發題目材料、禁止併入第三方 evaluation suite;且為純問答 + LLM 評審 |
| **NetlistBench** (WoshiMayou) | 2 | ⚠ NOASSERTION → 細查後 = 程式 Apache-2.0 / 資料 CC-BY-4.0 | SPICE netlist 可靠性 | **2026-12-20 已收 2342 題**(edit 1542 / equivalence 100 / recognition 700;重用上游官方 oracle)|

### 2.2 觀察級(論文存在、repo 未開源或找不到)

ChipBench(AnyEvalOrg,0★)、RTLBench、RealBench、ChipVerilog(OpenCores 大規模)、
VHDLBench、ScaleBench、Long-Horizon Analog Design Bench、AMS-IO-Bench、AMS-SizingBench、
SHARP(SystemC HLS)、GoGoTB、CLOSER-Bench、PostEDA-Bench、Agentic DRC Benchmark
(DAC 2026)。動作:掛觀察清單,repo 開源即重評。

### 2.3 待授權 / 拒收留痕

- TicTacBench(既有決定:無 LICENSE 待官方聲明)
- VeriThoughts(25★,NeurIPS 2025,repo **無 LICENSE 檔** — 預設拒收;formal-判分面可惜,可聯繫作者問授權)
- assertion_data_for_LLM(32★,**無 license** — 預設拒收,除非拿到授權)
- HardSecBench / SafeGenBench:paper 級,repo/license 待查

## 3. DFT / CDC 缺口調查結論(你要的「有的話當然好」)

- **DFT(ATPG/test insertion)**:LLM benchmark **真空白** — 最接近的是 ChatTest(DATE 2026)、
  ChatFCM(ICCAD 2026)論文與 ConfiBench 的 testbench 面,無可收錄的獨立資料集。
- **CDC**:同樣空白 — 只有方法論文(MSI metastability injection 等)與 LLM 知識 wiki,
  無 benchmark 資料集。
- 結論:缺口屬實;兩條路 ① 觀察 Si2 LBC(CVDP 的產業聯盟,承諾擴 categories)②
  我們自造小規模題(用既有工具鏈 sby 可做 CDC 檢查題、OpenROAD/atpg 面可自造 DFT 題)—
  自造 = 新工程,建議排在收錄現成候選之後。

## 4. pack 收口

所有收錄物 = repo 內容(fixture 進 `tests/`、轉錄器進 `tools/`、快取 pin 進
`vendor/MANIFEST.txt`),`tools/pack.sh` 自動隨包;每輪收錄後跑
`tools/baseline.sh local` 全綠再出 tarball。

## 5. 方法備忘(重跑此調研時)

管道:arXiv(LLM4EDA 調研線 + NeurIPS/ICCAD/DAC/DATE/ASP-DAC benchmark 章節)→
GitHub search/stars → awesome 清單交叉
([ai4eda](https://ai4eda.github.io)、[awesome-agentic-chip-design](https://github.com/ChipMind-CAS/awesome-agentic-chip-design)、
[awesome-open-ic](https://github.com/vibeic/awesome-open-ic)、[Awesome-LLM-Circuit-Agent](https://github.com/qhy991/Awesome-LLM-Circuit-Agent))→
`gh api repos/<owner>/<repo>` 批量驗 stars/license。
