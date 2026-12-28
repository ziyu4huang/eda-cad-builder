# eda-cad-builder — Offline Open-Source IC Design Workflow

以 [yosyshq/oss-cad-suite-build](https://github.com/yosyshq/oss-cad-suite-build) 為藍本起家,
現在的目標是**一套離線可重建的完整開源 IC 設計工作流**:

```
規格 ──→ RTL ──→ 模擬/形式驗證 ──→ 綜合 ──→ STA ──→ P&R ──→ GDS ──→ DRC/LVS/PEX ──→ 後模擬
(XLS/DSLX)  (Verilog, SV,      (iverilog, verilator, cocotb,  (yosys)  (OpenSTA) (OpenROAD)  (Magic,      (ngspice)
             Amaranth, migen)   sby + z3/yices/boolector/bitwuzla)                    netgen, KLayout)
                                                     └────────── FPGA 原型:iCE40 / ECP5 ──────────┘
軟體:RISC-V cross toolchain(GCC + picolibc)→ 指令記憶體 → 模擬 / OpenOCD
```

- **所有依賴原始碼就地化**:全部 vendor 進本 repo(`vendor/`),離線機器可完整重建;
  來源 pin 記錄在 [vendor/MANIFEST.txt](vendor/MANIFEST.txt)。
- **native build**:不用 docker cross-image;支援 Linux x64/arm64 與 macOS arm64。
- **套件自含 CPython runtime**:離線機**不需要 python3**。
- **STA 引擎單一建置**:OpenSTA 只編一次 — standalone `sta` 與 OpenROAD 共用同一份 `libOpenSTA.a`。
- **資料與重型工具不進 core**:PDK、KLayout、cross toolchain 切到 sibling repo
  `eda-cad-builder-pdk-*` / `eda-cad-builder-klayout` / `eda-cad-builder-toolchain-*`(見 [docs/external-repos.md](docs/external-repos.md))。

## Repo 家族(`eda-cad-builder-*`)

| Repo | 角色 |
|---|---|
| **eda-cad-builder**(本 repo)| 核心:C/C++/Python 離線工具鏈、verify 閘、agent-IC benchmark harness |
| [eda-cad-builder-rust](https://github.com/ziyu4huang/eda-cad-builder-rust) | 第二核心:vendored lab-emi RustEDA、receipt-driven scoring |
| [eda-cad-builder-pdk-sky130](https://github.com/ziyu4huang/eda-cad-builder-pdk-sky130) | 共用 PDK 資料(sky130;`tarballs/` 給本 repo、`rusteda-e7a6777d/` 給 rust)|
| [eda-cad-builder-pdk-ihp](https://github.com/ziyu4huang/eda-cad-builder-pdk-ihp) | 共用 PDK 資料(IHP SG13G2)|
| [eda-cad-builder-klayout](https://github.com/ziyu4huang/eda-cad-builder-klayout) | 預建 KLayout wheel |
| [eda-cad-builder-bench-cvdp-heavy](https://github.com/ziyu4huang/eda-cad-builder-bench-cvdp-heavy) | CVDP heavy context bundles(benchmark 資料)|

規則(相對 submodule URL、路徑 = repo 名去前綴、shared PDK 的 pin 以**資料內容**一致為準)=
[docs/external-repos.md §0b](docs/external-repos.md)。Sibling(非家族):[rust-cad-suite](https://github.com/ziyu4huang/rust-cad-suite)— 從零重寫的 Rust EDA 工具。

## 現況(2026-12-13)

| 鏈段 | 已有 | 狀態 |
|---|---|---|
| 模擬 | iverilog、verilator、ngspice 47(`fft` 走 FFTW 3.3.11,靜態連結)、cocotb 1.9.2 | ✅ |
| HDL 前端 | Amaranth、migen、fusesoc / edalize;XLS(DSLX HLS) | ✅ |
| 綜合 | yosys + ABC(TCL / plugins) | ✅ |
| 形式驗證 | sby / eqy / mcy + z3 / yices / boolector / bitwuzla | ✅ |
| ASIC | OpenSTA、OpenROAD 26Q4(floorplan / PDN / place / CTS / route / OpenRCX / psm) | ✅ |
| FPGA | icestorm + nextpnr-ice40、prjtrellis + nextpnr-ecp5、openFPGALoader | ✅ |
| 真設計基線 | [SERV](https://github.com/olofk/serv) RV32E — synth / fusesoc / ECP5 / STA / P&R / cocotb / formal 全鏈 | ✅ |
| spec → GDS | `tools/xls2gds.sh`(mac16) | ✅ MVP |
| 物理驗證 | Magic 8.3(DRC / 萃取 / ext2spice)、netgen 1.5(LVS) | ✅ Phase 6(SCMOS 閉環 + sky130 signoff,見下)|
| 第二真設計基線 | [Ibex](https://github.com/lowRISC/ibex) v2.1.0 RV32IMC — lint + Verilator 執行程式 + yosys `read_slang` 綜合(12.5k cells)+ **ORFS sky130hd P&R e2e → GDS、Magic DRC 0** | ✅ Phase 8(綜合經 yosys v0.71 內建 sv-elab;P&R 為 A6)|
| ORFS 相容層 | [ORFS](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) 26Q4 flow 子集(`share/orfs`)+ sky130hd platform + klayout shim — sky130hd/gcd e2e:套件工具鏈 synth→P&R→GDS,**Magic DRC 0、netgen LVS match uniquely**;sky130hd/ibex(Ibex v2.1.0,slang 綜合)為第二設計 | ✅ Phase 7(消費端接線;signoff 走 Magic/netgen × sky130A)|

驗收:verify **141 項**(兩平台;ORFS sky130hd/gcd e2e + Magic DRC 0 + netgen LVS 為
最重的一項);regression darwin 64 PASS / linux 66 PASS、0 FAIL(yosys 上游回歸
升級至 v0.71 的 39 個 suite);docker 斷網全測(build+verify+regression+audit 零網路)。

### 還缺什麼(往完整工作流補)

| 缺口 | 為何需要 | 規劃 |
|---|---|---|
| **klayout CLI 執行檔** | ORFS 內附的 sky130 klayout DSL deck(`.lydrc/.lylvs`)需要 CLI binary;wheel 只有 Python 模組(現以 Magic/netgen × sky130A 替代)| B5 |
| **RISC-V 軟體工具**(R0 組譯器 ✅ 已進 `tools/rvasm.py`;binutils/GCC cross 必要才上) | 晶片要跑軟體;EDA 工具本身不需要 GCC cross。GCC cross 數百 MB → external、optional | Phase 9(D1 R0 ✅) |
| cocotb 2 core pin 消解(variant 2.0.1 + pytest 8.3.2 已裝 = E4a)| CVDP pin;鑑別後決策 = 升 core pin 或 harness 層留用 | Phase 10(E4b 後半)|
| DFT(ATPG/BIST)、SRAM 編譯器、CDC | 量產必備;開源選項有限 | 評估中 |
| gdsfactory、類比版圖 | 類比 agent benchmark 的工具 | 後段 |

簽核邊界:foundry 級 signoff deck(Calibre/ICV)是商用的 — 開源鏈的天花板是
**MPW 投片前的自檢**;ARM 沒有開源 RTL 與標準庫,本 suite 在 ARM 流程裡是
「授權 IP + 商用 PDK 之外的離線驗證/整合位」。RISC-V 是能全開源閉環的路。

## 路線圖

| Phase | 內容 | 驗收 |
|---|---|---|
| 1–5 ✅ | ICE40 e2e、Python 工具鏈 + ECP5 + 形式、OpenROAD P&R + ngspice + cocotb、SERV 基線、XLS | 見 [docs/MVP.md](docs/MVP.md) |
| **6** | 物理驗證閉環:Magic、netgen(core)+ KLayout(external `eda-cad-builder-klayout`)| 8 個 gate:DRC 正反、萃取 → SPICE、GDS 讀回、LVS 正反(✅ darwin;KLayout 與 sky130 版的回驗待 PDK repo)|
| **7** | sky130(external `eda-cad-builder-pdk-sky130`)+ ORFS 相容層 | ✅ ORFS sky130hd/gcd e2e(套件工具鏈)+ **Magic DRC 0 + netgen LVS match**(signoff 走 Magic/netgen × sky130A;klayout DSL deck 待 CLI = B5)|
| **8** | Ibex 基線:模擬 ✅(Verilator)/ 綜合 ✅(yosys v0.71 `read_slang`,12.5k cells)/ **P&R ✅(A6:ORFS sky130hd e2e → GDS + Magic DRC 0;regression `e2e/orfs-ibex`)** | 3 個 gate + A6。舊發現「yosys 0.44/iverilog 內建前端不吃套件限定型別」已隨升級消解(見 [sv-frontend.md](docs/sv-frontend.md) 與 [agent-benchmarks.md](docs/agent-benchmarks.md) §3.3)|
| **9** | RISC-V 軟體:**R0 組譯器 ✅**(`tools/rvasm.py` RV32I/E;SERV 實跑組譯產出 e2e);binutils / GCC cross + picolibc 為後續、optional external | SERV / Ibex 跑編譯出來的程式 |
| **10** | Agent 評測 harness:**骨架 ✅**(`tools/agentbench/`:verify/run/report/feedback/selfcheck/sweep/diff + task.yaml 契約 + 隔離/預算/ metric 層 + selftest 十六斷言 gate;回饋通道 = private 判決訊號的白名單過濾(逐 verifier 回饋政策),`run --rounds` 重試迴圈,工具呼叫計數 shim,agent 端自檢工具迴圈(`selfcheck`,呼叫預算))+ 工具鏈 variants;收題動線技能 `.agents/skills/eda-bench-collect` | 轉錄的公開 benchmark 可重現評分(CVDP 268 ✅;VeriScope 501/568 ✅ 2026-12-16;**ADB 50/50 ✅(3 題僅 Linux 計分)、RTLLM 40/50 ✅ 2026-12-17** — 產生器雙向自檢兩平台,
平台限定題以 `platforms:` 閘處理;SL4 A/B diff 協定 ✅)|
| **11** | 自我改進迴圈:評測失敗 → 分類 → 修工具鏈 / 養 skill → 回歸 → 分數回升 | 一次完整紀錄進 docs(SL0–SL4 ✅;SL5 於 63 題分層樣本面實跑 ✅,全量 268 待排;SL5-b ① 工具迴圈實跑 ✅ 2026-12-17 — 同 14 題 0/14,量到瓶頸 = 每步思考量而非工具,探針報告 §9) |

## 評測 AI Agent 與自我改進

本 suite 要同時是「IC 設計工作流」與「**評測 agent 做晶片設計能力的環境**」。
兩者所需其實是同一份清單:現有 benchmark(CVDP、VeriScope、CLOSER-Bench、TicTacBench、
Analog Design Bench、AnalogLayoutWorld…)幾乎都跑在
Yosys + OpenROAD/ORFS + sky130 + KLayout/Magic/netgen + ngspice 上 — 也就是上面
Phase 6–7 要補的東西。完整查證(各 benchmark 的工具 pin、評分方式、授權、與二手
摘要的出入)與 harness 設計見 **[docs/agent-benchmarks.md](docs/agent-benchmarks.md)**。
現況帳本(have/can-have/out-of-wall)見 **[docs/agent-ic-baseline.md](docs/agent-ic-baseline.md)**。

要點:

- **Verifier 與 agent 沙箱隔離**,預算(模擬 / 綜合 / PnR 次數、時限)由 wrapper 計量,
  有效性閘(功能·LEC·DRC·LVS…)先於分數 — 取自各 benchmark 被 reward hacking 之後的實證設計。
- **兩條自我改進迴圈**:A)工具鏈 — 評測暴露的工具缺陷回修 builder/flow/pitfalls,
  由既有回歸三件套守門;B)agent 技能 — 驗證過的軌跡蒸餾成 skill,在 held-out 私有題上評分。
- 分數與工具鏈 commit 綁定,所以「工具鏈變更 → agent 分數變化」可量測、可回歸。

## 快速使用

```bash
# 1)(僅在有網路的機器)抓取並就地化所有依賴原始碼
tools/vendor.sh

# 2)離線建置(需:cc/c++, make, perl, bash, tar, xz — 不需要 python3;
#    cmake 也不需要:第二組件即 vendored cmake 自舉,host 端有 cmake 反而要移除)
tools/build.sh                # 全量
# START=boost tools/build.sh  # 從某組件續建
# ONLY=yosys tools/build.sh   # 只重跑單組件
# GROUP=fpga,synth tools/build.sh  # 選擇性建置:群組閉包(組件單一真相表 =
#                                   # builder/components.tsv;fpga/synth/asic/sim/formal/hls)
# STAGE=boot|libs|frozen tools/build.sh  # 階段前綴(base 層)
# tools/build.sh --list-sources GROUP=hls  # 印閉包需要的 vendor 來源(partial clone 食譜)

# 3)打包可搬遷 tarball
tools/pack.sh

# 4)驗證(141 項:ICE40/ECP5 端到端 + STA + P&R + 模擬 + ngspice + sby/smtbmc
#    + icebox + python HDL + cocotb + fusesoc + SERV 真設計基線全鏈
#    + XLS HLS 前端 spec→GDS + Magic/netgen 物理驗證閉環 + Ibex 基線
#    + ORFS sky130hd/gcd e2e → Magic DRC 0 → netgen LVS + RISC-V R0 組譯器
#    + agentbench harness selftest + ADB 判定層自檢 / 官方結構閘反例 / 平台閘
#    + RTLLM 對拍 + ngspice fft 走 FFTW 對拍)
tools/verify.sh

# 5)MVP spec → GDS 全鏈(XLS HLS 前端; DSLX spec → IR → opt → Verilog
#   → asap7 綜合 → OpenROAD P&R → GDSII;模擬驗證給第 4 參數)
tools/xls2gds.sh tests/xls/spec/mac.x mac16 /tmp/mac-work tests/xls/mac_tb.v

# 6)各工具上游回歸測試 → baseline 摘要(docs/regression-baseline-<os>-<arch>.md)
tools/regression.sh

# 輔助
tools/audit-offline.sh        # 離線性稽核(零網路 + vendor 完整/純淨)
tools/test-linux-docker.sh    # (可選)docker 斷網驗證 Linux 建置
```

### 只想下載部分來源(partial clone)

repo 的契約是 vendor 全量(樹快照 ~302 MiB);只想動某一條產品線時,可用 GitHub
partial clone(`--filter=blob:none`)+ sparse-checkout 只取閉包需要的來源(`tools/build.sh --list-sources GROUP=` 給食譜)— 
指令、各 profile 食譜與 sparse 樹行為差異(sparse 樹不能跑全量驗收)見
[docs/repo-layout.md](docs/repo-layout.md) §3。

## 產出

`output/oss-eda-suite-<os>-<arch>.tar.xz` — 解壓後:

```bash
tar -xf oss-eda-suite-*.tar.xz
source oss-eda-suite/environment
yosys --version && nextpnr-ice40 --version && nextpnr-ecp5 --version \
  && sby --version && z3 --version && sta -version && openroad -version \
  && ngspice -v && fusesoc --version && python3 -V
# python3 = 套件自含的 CPython(sby/eqy/mcy/icebox/amaranth/migen/cocotb/fusesoc 全用它)
```

## 文件

- [AGENTS.md](AGENTS.md) — **agent 工作指南**(動線、鐵則、環境、驗收標準;動工前先讀)
- [docs/MVP.md](docs/MVP.md) — 各 Phase 範圍、放棄清單、成功判準
- [docs/repo-layout.md](docs/repo-layout.md) — repo 體積量測、減肥計畫、凍結帶 vs 活躍帶拆分模型
- [docs/pitfalls.md](docs/pitfalls.md) — 已踩過的坑與修法(症狀索引;**新增/升級組件前先掃**)
- [docs/offline-rebuild.md](docs/offline-rebuild.md) — 離線重建手冊(各組件建置法)
- [docs/upstream-notes.md](docs/upstream-notes.md) — 上游架構學習筆記與取捨
- [docs/pdk-evaluation.md](docs/pdk-evaluation.md) — 開源 PDK 評估(sky130/gf180 體積與成本)
- [docs/external-repos.md](docs/external-repos.md) — PDK / cross toolchain 切 external repo 的規則、介面契約與 RISC-V toolchain 規劃
- **External repos**:[eda-cad-builder-pdk-sky130](https://github.com/ziyu4huang/eda-cad-builder-pdk-sky130)(sky130 HD 家族,391 MB)、[eda-cad-builder-klayout](https://github.com/ziyu4huang/eda-cad-builder-klayout)(KLayout 0.30.14 wheel × 4 平台)— core 以 `vendor/EXTERNAL.txt` pin,`tools/fetch-external.sh`(網路機)取 mirror
- [docs/todo.md](docs/todo.md) — **TODO 清單**(SV 前端 / ORFS / Linux 收尾 / RISC-V 軟體 / agent harness,逐項可勾)
- [docs/agent-benchmarks.md](docs/agent-benchmarks.md) — AI agent IC 設計 benchmark 查證、差距矩陣、評測 harness 與自我改進迴圈設計
- [docs/agent-ic-baseline.md](docs/agent-ic-baseline.md) — **Agent IC 自動化基線帳本**(工具鏈 / 真設計 / benchmark 覆蓋:have・can-have・out-of-wall + 基線定義)
- [docs/regression-baseline-darwin-arm64.md](docs/regression-baseline-darwin-arm64.md) /
  [docs/regression-baseline-linux-arm64.md](docs/regression-baseline-linux-arm64.md) —
  兩平台回歸 baseline(`tools/regression.sh` 產出,含速度/硬體表頭)
- [vendor/MANIFEST.txt](vendor/MANIFEST.txt) — 每個 vendored 來源的 URL 與版本 pin

## 測試 fixture(`tests/`)

## 授權(License)

自有程式碼(`builder/`、`tools/`、`patches/`、`tests/`、`docs/`、`.agents/`)= **Apache-2.0**,
見 [LICENSE](LICENSE)。`vendor/src/*` 與 `vendor/external/*` 是上游來源樹,**各自沿用上游授權**
(隨來源樹內的 LICENSE / COPYING);每個來源的授權與證據檔登記在
[`vendor/LICENSES.tsv`](vendor/LICENSES.tsv)(人工確認;`tools/license-lint.sh` + audit 把關:
新增 vendored 組件必補一列)。其中含 copyleft 工具(GPL / LGPL 的 yosys 工具鏈、OpenROAD、
iverilog、ngspice 等)— 本 repo 是**建置腳本與來源 pin 的集合**,散布時以各上游授權為準。

每個目錄對應 verify.sh 的 gate 群:`tests/serv/`(真設計基線)、`tests/pnr/`(asap7
trimmed fixture + OpenROAD flow)、`tests/cocotb/`、`tests/formal/`、`tests/ecp5/`、
`tests/ngspice/`、`tests/pyhdl/`、`tests/mcy/`。fixture 一律**離線可跑、隨 repo commit**;
需要網路的前置(來源抓取/trim)放 `tools/*.sh` 產生器(見 `tools/make_asap7_pnr_fixture.sh` 慣例)。
