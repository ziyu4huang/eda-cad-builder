# eda-cad-builder(Offline OSS CAD Suite Reproduction)

以 [yosyshq/oss-cad-suite-build](https://github.com/yosyshq/oss-cad-suite-build) 為藍本,
重現一套開源 EDA 工具鏈(**綜合 → 形式驗證 → STA → 布局繞線 → 模擬 → SPICE → 燒錄**),但:

- **所有依賴原始碼就地化**:全部 vendor 進本 repo(`vendor/`,含 SERV 真設計基線),
  離線機器可完整重建;來源 pin 記錄在 [vendor/MANIFEST.txt](vendor/MANIFEST.txt)。
- **native build**:不用 docker cross-image;支援 Linux x64/arm64 與 macOS arm64。
- **套件自含 CPython runtime**:離線機**不需要 python3** — 建置期(meson/pytrellis/chipdb)
  與執行期(sby/eqy/mcy/icebox/amaranth/migen/cocotb/fusesoc)全部用套件內 `bin/python3`。
- **STA 引擎單一建置**:[OpenSTA](https://github.com/The-OpenROAD-Project/OpenSTA) 只編一次 —
  standalone `sta` binary 與 [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD)
  (`USE_SYSTEM_OPENSTA=ON`)共用同一份 `libOpenSTA.a`。

工具清單:yosys(TCL/plugins)、nextpnr-ice40、**nextpnr-ecp5**、icestorm(+icebox 群)、
iverilog、verilator、openFPGALoader、**sta(OpenSTA)**、
**openroad(26Q4,佈局/時脈/繞線/時序簽核)**、
**ngspice 47(SPICE 電路模擬)**、
**sby / eqy / mcy(形式驗證/等價檢查/突變覆蓋)**、
**z3 / yices / boolector(+btormc)/ bitwuzla(SMT solvers)**、
**ecppack / ecpunpack / ecppll(ECP5 位元流)**、
**amaranth / migen(python HDL)**、
**cocotb 1.9.2(python testbench)+ fusesoc 2.1 / edalize 0.4.1(核心專案管理)**。

## 現況(2026-12-12)

| 階段 | 內容 | 驗收 |
|---|---|---|
| Phase 1 | ICE40 端到端 + ASIC STA/PnR 鏈 | 兩平台全綠 |
| Phase 2 | Python 工具鏈 + ECP5 + 形式驗證(SMT)鏈 | 兩平台全綠 |
| Phase 3 | OpenROAD P&R e2e(asap7)+ ngspice + cocotb/fusesoc | 兩平台 verify 45/45 |
| **Phase 4** | **真設計基線:[SERV](https://github.com/olofk/serv) RV32E CPU** — synth / fusesoc / ECP5 / STA / P&R / cocotb / formal 全鏈 | 兩平台 verify 56 項;regression darwin 49 PASS、linux 50 PASS |
| **Phase 5** | **HLS 前端:[Google XLS](https://github.com/google/xls)** — DSLX spec → IR → opt → Verilog + spec→GDS 全鏈 MVP(mac16) | 兩平台 verify 61 項;regression darwin 52 PASS、linux 54 PASS(docker 斷網全測:build+verify+regression+audit 零網路) |

真設計基線:SERV(bit-serial RV32E,~2.1kGE,世界最小 RISC-V、多次 tapeout 實績)
取代玩具 counter 成為全工具鏈的驗證載體 — fixture 在 `tests/serv/`(含 wrapper、
匯流排 TB、cocotb TB、formal harness、asap7 P&R flow),詳見
[docs/MVP.md](docs/MVP.md)「Phase 4」段與 [docs/pitfalls.md](docs/pitfalls.md)「Phase 4」段。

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

# 4)驗證(61 項:ICE40/ECP5 端到端 + STA + P&R + 模擬 + ngspice + sby/smtbmc
#    + icebox + python HDL + cocotb + fusesoc + SERV 真設計基線全鏈
#    + XLS HLS 前端 spec→GDS)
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

repo 的契約是 vendor 全量(~520 MiB packed);只想動某一條產品線時,可用 GitHub
partial clone(`--filter=blob:none`)+ sparse-checkout 把首次下載壓到 175–438 MiB —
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
- [docs/regression-baseline-darwin-arm64.md](docs/regression-baseline-darwin-arm64.md) /
  [docs/regression-baseline-linux-arm64.md](docs/regression-baseline-linux-arm64.md) —
  兩平台回歸 baseline(`tools/regression.sh` 產出,含速度/硬體表頭)
- [vendor/MANIFEST.txt](vendor/MANIFEST.txt) — 每個 vendored 來源的 URL 與版本 pin

## 測試 fixture(`tests/`)

每個目錄對應 verify.sh 的 gate 群:`tests/serv/`(真設計基線)、`tests/pnr/`(asap7
trimmed fixture + OpenROAD flow)、`tests/cocotb/`、`tests/formal/`、`tests/ecp5/`、
`tests/ngspice/`、`tests/pyhdl/`、`tests/mcy/`。fixture 一律**離線可跑、隨 repo commit**;
需要網路的前置(來源抓取/trim)放 `tools/*.sh` 產生器(見 `tools/make_asap7_pnr_fixture.sh` 慣例)。
