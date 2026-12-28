# Agent 評測 Benchmark 研究 → 工具鏈支援設計

> 目的:本 repo 的定位已從「離線 OSS CAD suite 重現」擴大為「**完整 IC 設計工作流**」
> (RTL → GDS → 物理驗證 → 軟體)。本文回答兩個問題:
> (1) 現有的 AI agent IC 設計 benchmark 各自需要什麼工具鏈?
> (2) 本 suite 要補什麼、怎麼暴露介面,才能(a)當評測環境、(b)靠評測結果自我改進?
>
> 查證日:2026-12-13(一手來源:各 repo README / arXiv 全文;數字以查證當下為準 —
> 這個領域每季都在變,二手摘要常過時)。

## 1. Benchmark 逐項查證

### 1.1 前端:RTL 設計與驗證

| | CVDP(NVIDIA)| VeriScope |
|---|---|---|
| 規模 | 783 題 / 13 類(生成、驗證、除錯、重用、規格對齊…);另有 heavy agentic 集(真 repo 以 git bundle 交付)| 568 bundle(L1 170 / L2 148 / L3 130 / L4 117 / L5 3;evaluated_tiers 標 L1=233…L5=3)| 
| 形式 | non-agentic + agentic 兩種格式;agentic 在 docker 內動檔案 | 每題 `problem.md` + `config.yaml` + `testbench.v`(恰三檔;reference.v 官方抽空;568/568 TB 印 `TEST PASSED`)|
| 工具鏈 pin | **Icarus v13_0、Verilator v5.038、Yosys 0.40、cocotb 2.0.1、pytest 8.3.2**;商業題需 Xcelium | **Icarus 12.0、Yosys 0.33、Verilator 5.020**(本轉錄 = iverilog v13 機判,pin 漂移未鑑別)|
| 評分 | Pass@1(多重取樣)、Pass@k;理解題用 BLEU/ROUGE + LLM 評分 | 功能通過率(部分給分)+ RTL 級六維評審 + 波形/Yosys 電路圖的 artifact 評審;60% 功能 + 40% 品質 |
| 授權/狀態 | **雙授權(2026-12-13 LICENSE 實查更正,初查「Apache-2.0」不精確)**:dataset 非代碼(題目 prompt/規格)= **CC BY 4.0**、dataset 代碼(TB/harness)= **Apache-2.0**;第三方題材見 NOTICE 逐組件歸因 — 轉錄 = 帶歸因即可;資料在 HF `nvidia/cvdp-benchmark-dataset`(reference 不公開)| bundle 三檔 = **CC BY 4.0**(dataset LICENSE.md;Dataverse doi:10.7910/DVN/IZOTLO);**2026-12-16 已轉錄 561/568 進本 repo**(`taskpack/veriscope/`;7 題拒收 = dataset 缺陷,見 §4.2)|
| 來源 | [repo](https://github.com/NVlabs/cvdp_benchmark)・[arXiv 2506.14074](https://arxiv.org/html/2506.14074v1) | [arXiv 2612.01356](https://arxiv.org/html/2612.01356v1)(NeurIPS 2026)|

### 1.2 後端:實體設計 / RTL-to-GDS

| | PDAgent-Bench | CLOSER-Bench | TicTacBench |
|---|---|---|---|
| 規模 | **343 題 / 8 類**(基礎知識 90、根因分析 21、報告解讀 11、STA 11、形式驗證 22、ECO 10、P&R vendor-1 88、vendor-2 90)| 一個規格配三題:spec→RTL、RTL→GDS、spec→GDS(跨階段)| 30 題(25 延遲不變 + 5 允許延遲變化)|
| 形式 | **主榜非 agentic**(單輪、無工具);開放版跑 Yosys + OpenROAD + **Nangate45** + FakeRAM。另有 PlaceReasoner-Bench(8 開源設計 × 2 die 比例)與 analog layout suite(**22 顆 SKY130 電路**,Claude Code 10 輪精修)| 預算分級:模擬 40/100/∞、綜合+STA 10/25/60、**全 PnR 3/8/20**、時限 4/10/24 h;隱藏條件(AXI 寬度、PVT corner、floorplan seed)防過擬 | 輸入次優 RTL + SDC;輸出 `optimized.v`;**post-PnR WNS=0 的比例**為主指標 |
| 工具鏈 pin | Yosys / OpenROAD / Nangate45 / FakeRAM 2.0 | **Yosys 0.64、Verilator、OpenSTA、ORFS flow、KLayout 0.30.7、Sky130HD**;image `openroad/orfs:26Q3-52-gc90beac09` | Yosys、**SymbiYosys**(等價檢查)、LibreLane + OpenROAD + OpenSTA |
| 評分 | pass@1/pass@5;PlaceReasoner 看 post-route PPA(DRC、TNS/WNS、繞線長、功耗、面積)| 有效閘 G = 功能·LEC·GLS·STA·route·DRC·LVS;R = G·exp(−Σ w·log 超標量);軌跡指標(進度曲線 AUC、首次可行時間、停滯)| Timing Closure Rate |
| 狀態 | [repo](https://github.com/fenggev56/PDAGENT-BENCH)(leaderboard)・[arXiv 2606.17253](https://arxiv.org/abs/2606.17253)(v8 2026-12-08)・**[HF 開源 dataset](https://huggingface.co/datasets/fenggev566/PDAgent-Bench_open)(2026-12-16 實查;~600 MB,QA 面 2 MB)**:133 QA(basic 90 / root-opti 21 / report 11 / sta 11)+ **PlaceReasoner 16 題全流程**(Yosys+OpenROAD+Nangate45+FakeRAM collateral 自含、post-route PPA 機判);授權 = `mixed-open-source`(QA 原創自作者、collateral 承上游條款);leaderboard repo 本體仍無 LICENSE。**分層判決 = QA rubric 面(122 題)與 vendor 腳本題要 LLM judge / 商用工具 = out-of-wall 不收;sta 11 題可機判面實為 0(有 answer 的 7 題全帶 PNG、無圖的 4 題 answer 被官方抽空);PlaceReasoner 16 題 = 後段正式收錄目標(帳本 §4a 序⑤)** | [arXiv 2607.16632](https://arxiv.org/html/2607.16632v1);repo 未附 | [arXiv 2609.23363](https://arxiv.org/html/2609.23363v1);**2026-12-16 已正式開源(`observerw/TicTacBench`,4.7 MB,30 題在 `dataset/`)但 repo 亦無 LICENSE 檔 → 不收,待官方授權聲明** |

### 1.3 類比 / 佈局

| | Analog Design Bench(長時程)| ICLayout-Bench | AnalogLayoutWorld |
|---|---|---|---|
| 規模 | 50 題(17 位設計者貢獻;analog/RF/AMS)| **165 題 / 13 PDK**(92 公開 + 73 私有;3 nm–180 nm)| 40 題(SKY130 專家審閱;放大器、參考源、電源管理、取樣、振盪器)|
| 任務 | 電晶體級 schematic 設計;交 DUT + 自診 testbench;**時限 2 h**(延伸到 6 h),單次模擬 ≤3 分鐘| 電晶體網表 → GDSII;物理驗證 + 寄生萃取 + 後模擬後才計分| 固定網表 → 版圖;交 `layout.gds` + 產生程式;**時限 3 h** |
| 工具鏈 pin | **ngspice + SKY130**(版本 pin 在 verifier 容器內)| 未在摘要列出工具名(附錄 A)| **gdsfactory、KLayout(DRC/LVS)、Magic(PEX)、ngspice、netgen、SKY130 + open_pdks** |
| 評分 | Pass@1(全數 acceptance 過才算);SpecScore 部分給分;**隔離 verifier**:只讓「宣告的電路」進入,隱藏評分 testbench 不可見| 通過物理/功能檢查後,效能 + 面積 0–100| DRC / LVS / PEX+後模擬;緊湊度、長寬比;權重 GDS .10 / LVS .10 / DRC .10 / 面積 .20 / 品質 .10 / 模擬 .40 |
| 狀態 | [arXiv 2609.33356](https://arxiv.org/html/2609.33356v1);HF `Arcadia-2026/analog-design-bench`(雙授權:題目文字 CC-BY-NC-4.0 / 代碼 Apache-2.0,**商業使用需書面許可**;**2026-12-17 已轉錄 50/50**(`taskpack/adb/`,§4.2;3 題 `platforms: [linux]` = 只在 Linux 計分)| [repo](https://github.com/lizhangmai/ICLayout-Bench)(MIT)・[arXiv 2611.12982](https://arxiv.org/html/2611.12982v1);**92 公開題在 HF dataset `lizhangmai/ICLayout-Bench`(data.parquet 僅 185 KiB;4 開源 PDK:FreePDK45/GF180MCU/IHP SG13G2/SKY130A),repo 本體 856 MB = 框架不入 core** | [arXiv 2611.16991](https://arxiv.org/html/2611.16991v1);**2026-12-16 已開源:`Nova-Silicon/AnalogLayoutWorld`(10 MB;Apache-2.0 預設,但 31/40 題承 ADB 內容 = CC-BY-NC-4.0、3 題 LOADBench = CC-BY-4.0、2 題 AJC = Apache-2.0 — 逐題 NOTICE 可收;需自建 layout verifier,DRC/LVS/PEX 工具面已齊)** |

周邊(同樣值得追):[VerilogEval](https://github.com/NVlabs/verilog-eval)(CVDP 前身)、
[RTLLM](https://github.com/hkust-zhiyao/RTLLM)(已轉錄 40/50,§4.2)、FluxBench(PicoRV32 RTL-to-GDS)、
EDA-env(UCSD,103 題 RL 環境)、Build-A-Chip-Bench、[Si2 LBC-bench](https://si2.org/introducing-the-lbc-bench-leaderboard-a-new-public-benchmark-for-llms-in-chip-design)。

### 1.4 與常見二手摘要的出入(查證後更正)

- PDAgent-Bench 不是「353 題 + 10 個全流程專案(TinyRISCV、AES-256)」:現為 343 題,
  主榜是**單輪非 agentic**;agentic 的只有 analog layout suite(22 顆電路)。做全流程
  評測應以 CLOSER-Bench 的設計為標竿,而不是 PDAgent-Bench 主榜。
- ICLayout-Bench 是 165 題 / 13 PDK(92 公開),不是「92 題 / 4 PDK」。
- SERV 在這些 benchmark 裡都**不是**任務設計;常見的是 PicoRV32、Ariane、Ibex、
  swerv、bp、VeriGPU。本 repo 的 SERV 基線是「驗證工具鏈的載體」,與 agent 評測的
  被測設計是兩回事 — Ibex/PicoRV32 需另備(見 §3)。

## 2. 需求 → 本 suite 差距矩陣

| 需求 | 誰需要 | 本 suite 現況 | 結論 |
|---|---|---|---|
| Icarus / Verilator / Yosys / sby / z3 | 全部前端 + TicTac | ✓(v13_0 / v5.054 / 0.71)| 有,但 **pin 皆不同**(見 §3.3 多版本)|
| OpenROAD + OpenSTA | 後端全部 | ✓ 26Q4 | 有 |
| **ORFS flow scripts** | CLOSER、FluxBench、OpenLane 系 | ✓ 26Q4 flow 子集(`share/orfs`;Phase 7)— sky130hd/gcd 與 **sky130hd/ibex(A6,read_slang 綜合)** 以套件工具鏈 e2e → GDS + Magic DRC 0 | ~~最大缺口~~ 已補(work HOME 隔離;`WORK_HOME` + `DESIGN_CONFIG` 一行跑完)|
| **sky130 HD**(LEF/lib/GDS/SPICE)| CLOSER、analog 三個 bench | ✓ external `eda-cad-builder-pdk-sky130`(volare 子集 + ORFS platform;Phase 7)| 已補 |
| Nangate45 | PDAgent 開放版 | 無 | 缺 → 同機制第二個 PDK repo |
| **KLayout** | CLOSER、AnalogLayoutWorld | ✓ wheel + `bin/klayout` shim(Phase 7);CLI binary 仍缺(B5)| 大半已補;deck 本尊待 B5 |
| **Magic / netgen** | AnalogLayoutWorld(PEX、LVS)、DRC 閉環 | ✓ core(Phase 6;sky130 signoff 閉環)| 已補 |
| ngspice + SKY130 models | analog 全部 | ngspice ✓,models ✓(隨 pdk-sky130)| 已補 |
| gdsfactory | AnalogLayoutWorld、類比版圖 | 無 | 缺(python 套件,依賴重 — Phase 後段)|
| **cocotb 2.0.1 + pytest** | CVDP | core cocotb 1.9.2;**2.0.1 + pytest 8.3.2 variant 已裝**(`_variants/cocotb2`,E4a)| 已補(variant 側;E4 決策 2026-12-13 定案 = 評測層常駐 pin,core 不動,見 [cvdp-plan-v1.md](cvdp-plan-v1.md) §3)|
| 隔離執行 + 預算計量 | CLOSER、CVDP、Analog Design Bench | `tools/agentbench/`(run/verify/report + task.yaml 隔離契約)| 已補(骨架 = E1;題目層 = 0)|
| 等價檢查 | TicTac(LEC)、CLOSER(LEC)| sby/eqy ✓ | 有 |

**結論**:工具面已補上 ORFS flow 層、sky130、KLayout(wheel)、Magic/netgen(2026-12-13,
Phase 6/7/8 + A6)— 「真實 RTL→GDS→DRC/LVS 閉環」已能以兩個真設計跑(SERV/asap7、
Ibex/sky130hd);真正剩的是 cocotb 2 + pytest 與 gdsfactory。**agent 評測需求與工作流
完整性需求是同一份清單** 的判斷不變。

## 3. 工具鏈層要做的事

### 3.1 ORFS 相容層(優先於一切)

多數後端 benchmark 透過 ORFS(`make DESIGN_CONFIG=...`)驅動 OpenROAD,並用
`OPENROAD_EXE` / `YOSYS_EXE` / `KLAYOUT_EXE` 環境變數指向 binary。本 suite 做法:

- core vendor ORFS 的 `flow/scripts` + `flow/Makefile` + `util` + 小設計子集
  (合計 ~1–30 MB;`platforms/` 793 MB 不進 core — 平台檔就是 PDK,走 external repo;
  切法與實測見 [external-repos.md](external-repos.md) §5)。
- `environment` 設好上述三個變數,使本 suite tarball 解開即可當 ORFS backend。
- 驗收:ORFS 內建設計在 sky130hd 跑出 DRC 0 / LVS 0 的 GDS(回歸 gate)。

### 3.2 物理驗證閉環

KLayout(DRC、GDS 檢視/腳本)+ Magic(DRC、PEX/ext2spice)+ netgen(LVS)+ sky130
tech 檔。GDS 不再是終點:`def2gds.py` 產物要能被讀回、驗、萃取寄生、丟 ngspice 後模擬。

### 3.3 版本漂移:多版本並存只是**暫時的鑑別工具**

各 benchmark 的 pin 互不相同(Verilator 5.020 / 5.038 / 我們 5.054;Yosys 0.33 / 0.40 /
0.64 / 我們 0.44;Icarus 12 / v13_0;cocotb 2.0.1 / 我們 1.9.2)。**終局不是長期養一堆
版本,而是單一、streamlined 的工具鏈** — 多版本並存是找出根因的腳手架:

1. **鑑別**:暫時把 benchmark 的 pin 版本並存裝到 `share/variants/<tool>/<ver>/`
   (PATH 前綴切換),同一批題目分別用「舊 pin 版」與「core 現行版」跑。
2. **定位根因差異**:兩版結果不同的題目 → 逐題比對,把差異歸類:
   (a) 新版工具的迴歸/行為改變(要修工具或回報上游);
   (b) 題目/測試台依賴舊版的寬鬆行為(題目側問題);
   (c) 我們的建置/包裝差異(builder、執行檔包裝、環境變數)。
3. **交給 agent 消解**:每筆差異開成一個任務 — 修 builder/包裝、補相容 patch、
   或在 harness 加一層轉譯 — 目標是 **core 現行版就能跑完該 benchmark**,不需要舊版。
4. **拆腳手架**:某個 benchmark 在 core 現行版全綠後,它的 variant 就刪掉;
   variants 目錄任何時候都只放「尚未消解」的差異。**常駐例外(2026-12-13 CVDP
   E4 決策)**:benchmark 本身 require 新版 API(CVDP TB 硬需求 cocotb 2)時,
   variant = **評測層常駐 pin**(harness verifier 專用,不進 stage/pack,不汙染
   工具鏈 core),不適用拆除規則 — 評測與工具鏈各用各的 pin。

守則:variants 不進 verify 主計數、不對外承諾支援;不為了單一 benchmark 改 core pin
(core pin = 最新且兩平台全綠的那一版);benchmark 主線的版本需求落在評測層
pin(harness verifier + variant),不改 core。

**差異清單**(benchmark × 差異 × 類別 × 狀態;消解即刪列):

| 差異 | 類別 | 現況 | 消解方向 |
|---|---|---|---|
| yosys 0.44 與 iverilog v13_0 的內建 SV 前端不吃「port/parameter 宣告裡的套件限定型別」(`ibex_pkg::alu_op_e`;第一個錯誤點 `ibex_alu.sv:10`)| (a) 工具能力 | **已消解(2026-12-13)**:yosys 升 v0.71 — v0.67 起內建 sv-elab(`read_slang`;slang 核心 v12.1),vendored Ibex `synth -top ibex_core` = 12,537 generic cells、零 patch(決定紀錄與實驗 = [sv-frontend.md](sv-frontend.md);yosys-slang 外掛路線因現行 tag 只支援 yosys ≥0.52 而放棄、sv2v 因無 Linux arm64 預建 + GHC 衝突離線契約而排除)。模擬維持 Verilator;iverilog 的前端限制仍在,但不影響綜合路徑 | ~~評估二選一~~ 完成 |
| cocotb 1.9.2 vs CVDP 要的 2.0.1 + pytest 8 | (b)/(c) | **已消解(2026-12-13 定案)**:鑑別 7 筆全在啟動契約/runner 形態(1.9 TB 原碼零改寫,E4b = [cvdp-plan-v1.md](cvdp-plan-v1.md) §3 表)。**決策 = CVDP 評測面走 variant(cocotb2 verifier),core pin 1.9.2 不動** — CVDP TB 硬需求 2.0(221/302 用 `unit=`),但評測層 pin 與工具鏈 core 分道;variant = 評測層常駐(非待拆腳手架),不進 stage/pack | ~~並存鑑別後決定~~ 完成 |
| Verilator / Yosys / Icarus 的其餘 pin 差 | 未分類 | 未驗 | 同上,逐 benchmark 鑑別 |

### 3.4 外部 repo(資料與重型工具)

PDK、cross toolchain 不進 core(見 [external-repos.md](external-repos.md)):
`eda-cad-builder-pdk-sky130`、`eda-cad-builder-pdk-nangate45`、
`eda-cad-builder-toolchain-riscv`。core 以 `vendor/EXTERNAL.txt`(URL + commit pin)
引用,offline builder 只讀本地 mirror,不觸網。

## 4. 評測層:`tools/agentbench/`

### 4.1 設計原則(取自各 benchmark 的實證教訓)

1. **Verifier 與 agent 沙箱隔離** — 只有宣告的產物(DUT 網表、GDS、`optimized.v`)
   跨界;評分用 testbench、PDK、腳本以 manifest 鎖 hash。Analog Design Bench 明講
   隔離是在 agent 企圖改 PDK 溫度係數之後才加強的;AnalogLayoutWorld:「agent 自報
   結果不算分」。CLOSER 進一步用隱藏 corner / seed 做 private 評分。
2. **預算是一級指標** — wrapper(不是 agent)計數工具呼叫(模擬 / 綜合+STA / 全 PnR)、
   token、時限;同時回報最終品質與進度曲線(AUC、首次可行時間、停滯段)。
3. **有效性先於分數** — CLOSER 的 G = 功能·LEC·GLS·STA·route·DRC·LVS,不過閘
   分數為 0;之後才比 PPA。TicTac 的 WNS=0 定義可直接沿用。
4. **重現性** — 容器/離線 tarball 內跑,`--network none`;每次 run 落
   `results/<bench>/<task>/<agent>/<ts>/`(軌跡 JSONL、工具呼叫、產物 hash、分數)。

### 4.2 目錄與檔案契約

```
tools/agentbench/
  agentbench.sh            # 入口:run / verify / report
  taskpack/<bench>/…       # 任務包:task.yaml(工具鏈 profile、預算、時限、指標)
                           #          public/(給 agent)  private/(verifier 專用)
  profiles.d/*.yaml        # 工具鏈 profile = PATH 前綴 + 環境變數(§3.3 variants)
  verifiers/               # 每種指標一個可獨立執行的 verifier(sim/lec/sta/pnr/drc/lvs/spice)
  results/                 # 每次 run 一個目錄(gitignore;摘要檔進 docs/)
```

`task.yaml` 欄位:`profile`(工具鏈)、`budget`(sim/synth/pnr 上限、秒數)、
`metric`(verifier 名 + 閾值)、`validity`(閘的組合)、`hidden`(private 輸入清單)。
任務包一律「轉錄」現有 benchmark 的公開題,不自創題目 — 這樣分數才能與公開
leaderboard 對照。已轉錄(2026-12-16 現況):

- **CVDP 268/302**(cocotb2 + cid007 synth/lint 面;`taskpack/cvdp/`)
- **VeriScope 501/568**(`taskpack/veriscope/`;sim-iverilog 機判 `TEST PASSED`;
  67 題拒收全歸類 = 61 退化 TB(TB 不例化 DUT,交什麼都過)+ 6 dataset 缺陷
  (4 保留字/非法識別字埠、2 TB 要求 problem.md 未宣告的埠 — 黑盒不可解);
  白盒 TB(TB 引用 DUT 內部訊號)以「介面自檢 stub 不適用」已記差異收題;
  `tools/make_veriscope_taskpack.sh` 決定性轉錄)
- **ADB 50/50**(2026-12-17;`tools/make_adb_taskpack.sh` + `tools/agentbench/adb_transcribe.py`
  決定性轉錄;private/ = 官方 verifier image 鏡像(tests/Dockerfile COPY 行為準),只改寫
  容器路徑 — AST **角色分析**:定義 / 路徑位置 → harness env,needle 位置(bench 原文替換鍵、
  `re.*` pattern、dict key、helper 引數位置的 deck 指引 f-string)保留容器路徑字面值;
  shell 引號感知;殘路徑 / 形態不明 fail-closed。
  verifier = 執行官方 gate(`check_circuit.py` 取自 base image 原文 + verify.py 轉錄)→ 讀
  官方 `reward.json`:solved ⇔ 全 checks 過;`partial` 進 metric 層。產生器雙向自檢
  (官方解必 PASS、starter 必 FAIL);mux、mixer 的確定性檢查與官方 reference 逐位數相同。
  **兩個決定計分方式的發現**(同日落地對策):(i) **建置組態** — 官方 ngspice binary 連
  `libfftw3`(`fft` 走 FFTW);無 FFTW 的內建 FFT 對 1 V 正弦峰值低估 8%、洩漏高 6×,
  頻譜純度 / IIP3 不可比 → suite 已 vendor fftw 3.3.11 + ngspice `--with-fftw3`(verify
  gate 對拍),mixer 題回收;(ii) **平台數值差** — macOS 的 libc 亂數流(`.option seed` 的
  MC 樣本)與 libm 收斂路徑使 3 題的官方參考解在邊際檢查不過(Linux 斷網容器 PASS;照
  provenance 建 ngspice-46 重跑數值與 47 一模一樣 → 與版本無關;官方數字定義在
  Linux/glibc)→ 這 3 題 task.yaml 標 `platforms: [linux]`(**平台閘**:其他平台 SKIP、
  不計分;`PLATFORM_ONLY` 表載證據,`--selftest` 驗限定仍成立)。`DYNAMIC_REJECT`(整題
  不產出)目前為空。
- **RTLLM 48/50**(2026-12-17 收 40、2026-12-20 回收 8;`tools/make_rtllm_taskpack.sh`;MIT)——sim-iverilog 機判
  `Your Design Passed`(官方 = vcs + 輸出含 Pass/pass),`srcs: private/ts.v` 等義官方
  `-timescale=1ns/1ns`;2 題維持拒收(radix2_div 官方參考解真算錯、ring_counter TB 無鑑別力),
  回收 8 題的修正全記錄於產生器表頭
- **VerilogEval 310/312**(2026-12-20;NVlabs,MIT;`tools/make_verilogeval_taskpack.sh` + `tools/agentbench/verilogeval_transcribe.py`;快取 `vendor/src/verilogeval-fixture/` @ c498220d,4.8 MB)—— 兩種形態:spec-to-rtl 154/156、code-complete 156/156;sim-iverilog 機判「agent 的 TopModule 對隱藏官方 RefModule 等價」(`Mismatches: 0 in N samples`,上游 sv-iv-analyze 的判準)。拒收 2 = spec-099(上游 ref/TB 埠不符)、spec-131(prompt 未指名 TopModule)。主樹重驗:`--check` 0 mismatch、正控 310/310 PASS、stub 310/310 FAIL;verify 抽樣閘 ×4(spec / cc 各 good + stub)
- **FVEval 262/379**(2026-12-20;NVlabs,Apache-2.0;`tools/make_fveval_taskpack.sh` + `tools/agentbench/fveval_{desugar,transcribe,verifier}.py` + `verifiers/fveval-pec.sh`;快取 `vendor/src/fveval-fixture/` @ 141afe7d,3.0 MB)—— 只收 NL2SVA 面(機器 212/300、人寫 50/79)。上游評分 = Cadence Jasper 的 PEC(加密 app,商用);本轉錄以 yosys/sby `mode prove` 重實作其語義:agent 斷言 ⇔ 參考斷言兩方向蘊含,**無界證明**。支援片段(`|->`、`|=>`、``、邊緣函式、共同 disable iff)內精確等價;片段外判 FAIL(與官方「不等價」同向 — 侷限:片段外的正確寫法也會被扣分)。靜態拒收 105 題逐題留痕(`taskpack/fveval/REJECTS.txt`,含上游括號不平衡資料缺陷 4 題);design2sva 192 題不收(無參考解;上游 TB 以 `bind` 掛載,yosys 不支援)。主樹重驗(走 `ab.py` 正式路徑):`--check` 0 mismatch、262 題正控全 PASS、平凡斷言 `assert(1)` 全 FAIL;verify 抽樣閘 ×3(good / bad / trivial)。
- **CorrectBench 153/156**(2026-12-20;AutoBench,MIT;`tools/make_correctbench_taskpack.sh` + `tools/agentbench/correctbench_{transcribe,verify,selftest}.*` + `verifiers/correctbench.sh`;快取 `vendor/src/correctbench-fixture/` @ a2dcd360,8.9 MB)— 評「agent 生成的 testbench 對不對」,在 iverilog 上完全機判:Eval1 = 交付 TB 餵 golden DUT 必過;Eval2 = 逐 mutant(1511 個)交付 TB 的判決須與 golden TB 一致(上游 `TB4_eval.py` 判準逐字)。拒收 3 題(2014_q3fsm、review2015_fancytimer、zero)= golden TB 對全部 mutant 都判 pass,verifier 無鑑別力。上游 Eval2b(GPT 參考 RTL)需 LLM 不收。轉錄修正逐題記 NOTICE:golden TB 的 `wire tb_mismatch` 宣告前移(iverilog 13 前向宣告;語義等價)、剔除 14 個編譯不過的 diff 片段 mutant(上游語義下 no-op)、正控交付物補 banner。主樹重驗(走 `ab.py` 全量):正控 153/153 PASS、stub 153/153 FAIL、壞語法 153/153 FAIL;**整合時修掉兩個子代理自檢沒測到的缺陷**:純數字題名(7420、7458)被 YAML 讀成 int 導致 ab.py TypeError(題名加引號)。verify 抽樣閘 ×3。
- **HLS-Eval 15/146**(2026-12-20;sharc-lab/hls-eval @ abb96f8b;`tools/make_hls-eval_taskpack.sh` + `tools/agentbench/hls-eval_{transcribe.py,verify_hlscpp.sh}` + `verifiers/hlscpp-run.sh`;快取 `vendor/src/hls-eval-fixture/` 8.9 MB)— 收 machsuite 10(BSD-3/ISC)+ llm4pqc 5(CC0/Apache-2.0/MIT)。判準 = 上游 `comparison.py` kind = exit_code:官方 self-checking C/C++ testbench 編譯 + 執行 rc==0(c-sim 是純 C,**不需 Vitis HLS**)。不收:QoR 面(延遲 / 資源 / pragma = 論文主面,需商用 HLS,恆定缺口)、rosetta 7 題(`ap_int.h`)、numeric_dump / exact_tokens 面(v2 候選)、XLS 3 題、其餘來源授權上游自標 pending / unresolved。**授權**:上游 repo AGPL-3.0;快取保留 LICENSE / LICENSING.md / THIRD_PARTY_NOTICES,題目資料逐題 NOTICE 記雙層授權。**2026-12-20 使用者裁決:照原樣收(接受快取含 AGPL 與授權未明之第三方內容)**。主樹重驗(走 `ab.py`):`--check` rc 0、正控 15/15 PASS、stub 15/15 FAIL;verify 抽樣閘 ×4。
- **FloorSet 11 題**(2026-12-20;IntelLabs/FloorSet @ 62734a5c;`tools/make_floorset_taskpack.sh` + `tools/agentbench/floorset_{pth,geom,transcribe,verifier}.py` + `verifiers/floorset-cost.sh`;快取 `vendor/src/floorset-fixture/` 35 MB,挑選規則見 PIN.txt)— 上游雖是 ML 資料集,但其 `iccad2026contest/`(ICCAD 2026 Contest Problem C)定義了完整任務:輸入每 block 目標面積 / 連接加權 / 五欄約束 → agent 產出 `floorplan.json` → 程式判定。判分 = contest 語義的開源重實作(純 python + numpy;stage 無 torch / shapely):硬約束可行 + HPWL / 面積對官方 baseline ≤ 1.25× + soft violations ≤ 參考解;官方參考擺放在 `litelabel_*.pth` 內(以受限 Unpickler 讀取,無 torch)。只收 Lite validation 11 案例區塊數 21–120;Prime(~35 GB 訓練資料)、PrimeTensorDataTest(多邊形解)、Intel 實測集(資料不在 repo)不收。主樹重驗(走 `ab.py` 全量):`--check` rc 0、正控 11/11 PASS、stub 11/11 FAIL、缺交付 11/11 FAIL;verify 抽樣閘 ×3。
- **NetlistBench 2342/2342**(2026-12-20;WoshiMayou/NetlistBench @ 413c56f4,arXiv 2608.12197;`tools/make_netlistbench_taskpack.sh` + `tools/agentbench/netlistbench_{transcribe,judge,selftest}.py` + `verifiers/netlistbench-oracle.sh`;快取 `vendor/src/netlistbench-fixture/` 41 MB)— SPICE 網表生成的可靠性評測,24 個題族:網表編輯 1542(交付網表對期望網表做 IR 比對)、等價判斷 100、結構識別 700。**判分重用上游官方 oracle 原文**(`scripts/eval_*.py`,只依標準庫),不自行重實作。授權分流:oracle 程式 Apache-2.0、題目資料 CC-BY-4.0(逐題 NOTICE)。零拒收。主樹重驗(走 `ab.py` 全量):`--check` byte-identical(15594 檔)、正控 2342/2342 PASS、空交付 2342/2342 FAIL、零 harness-error;verify 抽樣閘 ×4。※ 本案由 Flash 子代理動工、因供應商 5 小時用量上限在收尾前中止,自檢 / 審查 / 整合由主 session 接手完成。
- **CVDP agentic / heavy(`cvdp_agentic`)162/167 題**(2026-12-20;NVlabs CVDP v1.1.0 的 `agentic_code_generation_no_commercial` 92 題 + `agentic_heavy_code_generation_no_commercial` 75 題;`tools/make_cvdp_agentic_taskpack.sh` + `tools/agentbench/cvdp_agentic_{transcribe,verifier,common,negctl}.py` + `verifiers/cvdp-agentic.sh`;jsonl 與 pin 在 `vendor/src/cvdp-fixture/`)— 多檔任務:`public/` 放起始檔(agentic = context 字典;heavy = repo 的 harness 編譯閉包 + 修改目標 + include 閉包,157 題合計 11.2 MB),agent 交付新增 / 修改的檔到 `solution/`(保留相對路徑),verifier 疊合後跑**官方 harness 原文**(cocotb 2.x runner + stage 的 iverilog / verilator;167 個 service)。**無正控**:上游未釋出任何參考解 — 已驗證的是初步層級:全數 157 題走 `ab.py`,起始檔交付 156/157 到 verifier 判 FAIL、空交付停 validity、HARNESS 0;抽樣確認官方 pytest 真的跑到 cocotb 測例。「正確設計會 PASS」**未驗證**,已寫進每題 NOTICE 與 task.yaml。不收:heavy 1 個 repo 的 bundle 超過 200 MB(SoomRV 1034 MB = 1 題)、`verilog_axi_0001`(需 `cocotbext`)。2026-12-20 使用者裁決後:體積上限 30 → 200 MB,另收 learn_fpga(1)+ cva6(4)= 5 題(新題負控已驗:起始檔交付 0 PASS、0 HARNESS),全 pack `--check` 162 題 byte-identical。heavy 的 context git bundle(35 個、296.9 MB)在 **external submodule** `vendor/external/bench-cvdp-heavy/`(repo `eda-cad-builder-bench-cvdp-heavy`;比照 sky130 / klayout,core 只記 gitlink + `vendor/EXTERNAL.txt` 的 pin)。verify 抽樣閘 ×2(起始檔交付必 FAIL)。
- AB3 sky130 自建題(格式標竿 CLOSER;不算轉錄)

### 4.3 自我改進迴圈

「self-improve」在本 repo 指兩件事,各有不同的修改對象與守門員:

| 迴圈 | 輸入 | 改什麼 | 守門 |
|---|---|---|---|
| **A. 工具鏈改進** | benchmark 失敗裡「工具造成的失敗」:前端吃不了的 SV、flow 在某類設計炸掉、錯誤訊息不足以讓 agent 修對 | builder/patches/ORFS wrapper、錯誤訊息包裝、`docs/pitfalls.md` | 既有回歸三件套(verify / regression / audit)+ 該 benchmark 重跑不得退步 |
| **B. Agent 技能改進** | 通過驗證的軌跡(哪些步驟真的把 DRC/WNS 修掉) | skill 函式庫(`.agents/skills/`)、任務指引、few-shot 範例 | 在 **held-out 私有題**上評分;公開題分數只作開發訊號 |

兩條迴圈共用同一份結果存檔,所以「工具鏈變更 → agent 分數變化」可被量測:
工具鏈 commit、agent 版本、模型、profile 全部記在 run 目錄裡,`report` 子命令輸出
逐任務 diff(`PASS→FAIL` 一律視為迴歸,與 `tools/baseline.sh` 同規則)。

### 4.4 防呆

- agent 的產物先過語法/介面檢查再進 verifier;verifier 讀的 PDK、testbench 一律
  從唯讀路徑取,不吃工作目錄裡的副本。
- 不接受 agent 自報的計時/面積/通過與否 — 一律由 verifier 重算。
- 私有題不得進任何 skill / few-shot / 文件;`tools/agentbench.sh check` 以
  grep 掃 skill 目錄對私有題的 module 名稱(污染檢查)— **已落地(2026-12-15,
  ab.py `check` 子命令 + verify gate:識別字 = hidden 清單檔名 + verilog module
  名,≥8 字元濾通用詞;掃描面破損 = FAIL 不放行;「文件」面靠收題人工把關)**。

### 4.5 分數與預算契約 v2(2026-12-15 設計定案;未實作)

> 動機:現行 result.json 只有 binary PASS/FAIL + 五桶,而收題判定表
> ([agent-ic-baseline.md](agent-ic-baseline.md) §4a)的下一批線需要部分給分
> (ADB SpecScore、VeriScope 功能達成數)、預算分級(CLOSER sim 40/100/∞、
> 全 PnR 3/8/20)與「可否對照官方」的明確標記。**契約現在定案、隨第一條需要
> 它的轉錄線落地**(YAGNI:先設計後實作,既有 275 pack 零差不受影響 —
> 新欄位全可選)。

1. **score 兩層模型**:gate 層 = 現行 overall(validity + verifiers 全 PASS,
   五桶分類照舊);metric 層 = verifier 回報連續量 `value/unit`。**不過 gate
   不計 metric**(CLOSER G 閘語義:有效性先於分數)。metrics[] 欄位從
   `{name, verdict}` 擴充為可選 `{name, verdict, value, unit, higher_is_better}`,
   report 另出一個 metric 欄;分數檔把「gate 通過率」與「metric 量」分欄記。
2. **budget 分級**:`budget` 從 `seconds` 擴充為可選
   `{seconds, calls: {sim?, synth?, pnr?}}`;wrapper 計數(= AB1b shim)進
   result.json `budget.calls`;分級數字逐題在 taskpack 標定,harness 不硬編。
3. **對照軸欄位**:taskpack 增可選 `comparable: yes|no|partial` + 註記 —
   「可重現(兩次零差)」與「可對照官方排行榜」是兩件事,cvdp 的 cid007 面
   (before-resynth 口徑)是 `partial` 先例;分數檔照此分欄,不混寫。
4. **判卷型 verifier**(PDAgent 主榜類 Q&A 題):新 verifier 類 = 逐題判卷腳本
   (exact-match 或 rubric),回 `{verdict, score}`;與 sim 型並列,不共用 expect
   行契約。

> 實作進度(2026-12-17):第 1 點 metric 層已落地(verifier 可選寫
> `rundir/metric-<verifier>.json` → `result.json` metrics `value/unit/higher_is_better/
> detail`;report 附數值與「metric 層平均」表;gate 不受影響;首用 = ADB 官方 `partial`);
> 第 2 點的 wrapper 計數已落地(AB1b shim → `rounds.json` `calls`;`budget.calls` 分級
> 欄位仍 YAGNI);第 3、4 點未實作。

### 4.6 回饋重試協定(agent-in-loop;2026-12-16 落地)

> 動機:SL5 探針([agentbench-glm54-probe.md](agentbench-glm54-probe.md))的單發
> 協定下,agent 失敗的 81% 是 tb-fail(盲寫、沒有任何回饋),另有一批只死在一行
> lint 警告或一行編譯錯誤 — 這些都是「有回饋就一分鐘」的失敗。agent-in-loop 的
> 第一個變因因此是**回饋通道**,不是換模型或加題。

1. **通道**:`ab.py feedback <taskpack> <verify run dir>` 由既有 `result.json` +
   `log-*.txt` 產回饋包;`ab.py run --rounds N` 把「FAIL → 回饋 → 再跑一輪」做成
   harness 迴圈(外部 LLM agent 的 runner 走同一條 `verify → feedback → 重派 →
   verify`)。契約細節見 [tools/agentbench/README.md](../tools/agentbench/README.md)。
2. **回饋等級是協定的一部分,分數檔必須標**:單發 / `outcome`(僅判定面)/
   `assert`(判定面 + TB 失敗訊息)三種協定 `comparable: no`、不可混比;等級記在
   回饋包表頭與 `rounds.json`。CVDP 官方形態是解題者自己跑 TB,故 `assert` 級
   (= 自己跑 TB 看得到的失敗輸出)是 agent-in-loop 的預設;`outcome` 級供需要
   更嚴格 oracle 隔離的實驗。
3. **洩漏邊界(恆定)**:TB 原始碼、traceback 細節、INFO 級 TB 日誌、私有檔名/識別字
   不進回饋 — 白名單 default-deny + AB5 私有識別字再濾一道;selftest 以合成 log
   固定這條邊界(verify gate)。
4. **迭代紀律**:一次只動一個變因 — 本輪 = 協定 `feedback-1`(assert 級、一輪重試、
   仍禁工具);下一輪才考慮「agent 端模擬迴圈」(允許 agent 呼叫工具,AB1b 計數開始
   有意義,需配呼叫預算)。
5. **首次實測(2026-12-16;GLM-5.4,63 題分層樣本面)**:`feedback-1` 對 26 個單發 FAIL
   題各派 1 次 → **37/63 → 48/63**(45 分預算內 45/63;3 個翻轉在 59–91 分才到);
   `feedback-2`(5 題)→ **49/63**。增益幾乎全在第一輪;synth 面積 / 類比量化面的回饋
   只有數字沒有診斷 → 第二輪零進展,所以下一個變因 = 「agent 端工具迴圈」或「預算
   放寬」(逐題帳與教訓 = 探針報告 §8)。

### 4.7 agent 端工具迴圈(toolloop;2026-12-17 落地 + 首次實測)

> 動機:§4.6 的第二輪在 synth 面積 / 類比量化面零進展 — 回饋只有數字、沒有「哪裡耗
> 面積 / 為什麼串音不夠」的診斷 → 第二個變因 = 開放 agent 端工具迴圈(AB1b 的 agent 端
> 工具計數從此開始有意義)。

1. **通道**:`ab.py selfcheck <taskpack> <solution> [--kind K]… [--tb F]… [--deck F]
   [--budget N] --log F.jsonl` = agent 在一輪內自己跑的檢查面,**只含不需要隱藏 TB 的
   資訊**:`compile` / `lint` / `synth`(題目自己的 cid007 閘 + 通用流逐細胞型別面積)/
   `sim`(agent 自備 TB)/ `spice`(公開 deck 或自備 deck)。永不執行私有 verifier
   (cocotb2 / ngspice-sky130 / orfs-sky130)、`private/` 路徑拒收、輸出過私有識別字
   過濾 → 洩漏邊界不變(契約 = [README](../tools/agentbench/README.md)「agent 端自檢」)。
2. **呼叫預算 = AB1b 的 agent 端工具計數**:每次呼叫每個 kind 記一行 JSON 到 `--log`
   (必填絕對路徑),累計達 `--budget`(預設 20)即拒絕(rc 2)。
3. **外部 agent 接法**:runner 端包裝腳本(`sc`)綁絕對路徑 / `--log` / `--budget`,agent
   不必知道 taskpack 路徑;任務書禁讀 `private/`、禁直接呼叫工具。**洩漏稽核別用
   `ab.py check`**(對 agent 產品有結構性誤報)— 改看「私有專有詞」(探針報告 §9.1)。
4. **首次實測(2026-12-17;GLM-5.4 `variant max`,同 14 個 FAIL 題各派 1 次、上限
   20 次/題)**:**0 / 14**,63 題面 49/63 不變;自檢 23 / 280、洩漏稽核 0。時間去哪了:
   工具 129 次合計 14.6 秒;完成的模型請求 69% 在等首 token(每步思考 5–20 分),90 分內
   每個 agent 只走 4–9 步;自備 TB 16 次 sim 有 13 次通過而交付全錯(自證)。**結論:
   迴圈的瓶頸是每步思考量,不是工具** — 下一個變因 = `variant` / 並發;回饋要帶可重現的
   失敗情境(探針報告 §9)。
5. **配套修復**:相對 `--roots` 的 sweep 讓 `AB_SRCS` 跟著相對 → 依賴源 cp 不到(SL4 A/B
   換呼叫形式才現形);pack 路徑一律絕對化 + selftest 第 12 斷言。

## 5. 分階段

| 階段 | 內容 | 驗收 |
|---|---|---|
| AB0 | ORFS 相容層 + sky130 external repo + KLayout(external)/Magic/netgen(= 工作流 Phase 6–7)| ORFS 內建設計 sky130hd:DRC 0、LVS 0 |
| AB1 | harness 骨架:`run/verify/report`、task.yaml、profile、預算計量、結果目錄 | 轉錄 VerilogEval 公開集,跑出逐題 PASS/FAIL 與 baseline 檔 |
| AB2 | 版本漂移鑑別(暫時並存 variants,§3.3)+ CVDP 公開集(cocotb 2 + pytest)— 計畫 = [cvdp-plan-v1.md](cvdp-plan-v1.md)(VerilogEval 棄用)| CVDP non-commercial 公開題可跑,分數可重現(兩次 run 零差);差異清單每筆有歸類與狀態 |
| AB3 | 後端任務包:以 CLOSER 的「RTL→GDS、預算分級、G 閘」格式自建 sky130 任務(輸入用 ORFS 設計 + 注入的時序違規)| TicTac 式 WNS 指標與 PPA 可量;DRC/LVS 閘有作用 |
| AB4 | 類比:ngspice + SKY130 models + 隔離 verifier(schematic 級)| 可跑 Analog Design Bench 公開題格式 |
| AB5 | 自我改進迴圈 A/B 接線 + 私有題污染檢查 | 一次完整的「失敗→分類→修工具鏈→回歸→分數回升」紀錄進 `docs/` |

AB3 之後才是「能評全流程」;AB1–2 先把前端評測做起來是因為成本低、題目現成、
且 immediately 暴露 cocotb/iverilog 版本問題。

## 6. 不做清單

- 不把任何 benchmark 的私有題/reference 解放進 repo;不自創「看起來像」的題目充數。
- 不為了單一 benchmark 改 core pin(走 variants)。
- 不讓 harness 觸網:agent 的模型呼叫在沙箱外,harness 內 `--network none`。
- PDK、toolchain、gdsfactory 本體不進 core git。
