# Agent IC 設計自動化基線(have / can-have / out-of-wall)

> 2026-12-13 快照 @ `e9e2bf287`(main,未 push)。定位:這份是「**agent 在本 repo
> 離線能做什麼**」的權威帳本 — 能力變更(新基線 / 新 benchmark 落地 / 新缺口)當場
> 改此檔並更新快照行。
> 上位文件:[agent-benchmarks.md](agent-benchmarks.md)(逐項查證與更正)、
> [cvdp-plan-v1.md](cvdp-plan-v1.md)(CVDP 執行計畫 + 多 benchmark 接續表 §2.5)、
> [core-external-split-plan-v2.md](core-external-split-plan-v2.md)(缺口去處判準)、
> [external-repos.md](external-repos.md)(pin 契約)、[todo.md](todo.md)(佇列)。

## 0. 一句話

> **離線(零觸網)可重現的完整 IC 設計工作流 + agent 評測環境**:RTL → 模擬 →
> formal → 綜合 → P&R → GDS → DRC/LVS → 類比 → 軟體執行,全部從 vendored 源重建;
> 題目資料一律「網路機抓 → 鐵則 3 產生器 → committed taskpack」,評分離線重現。

## 1. HAVE — 工具鏈層(58 組件;兩平台 docker 斷網從源重建)

| 工作流段 | 在線能力(全離線) |
|---|---|
| RTL 前端/模擬 | yosys v0.71(內建 `read_slang`,吃全套 SV)・iverilog v13_0・Verilator・cocotb 1.9.2(core pin)+ **cocotb 2.0.1 / pytest 8.3.2 variant**(2026-12-13,`_variants/`,E4a)|
| formal | SBY/smtbmc × yices・bitwuzla・boolector・z3(SERV ALU 組合性質實證)|
| 綜合/實體 | OpenSTA・OpenROAD 26Q4(floorplan→place→CTS→route→RCX→psm)・ORFS 26Q4 flow + sky130hd platform(slang 前端零 patch)|
| signoff | Magic 8.3(DRC/萃取/ext2spice)・netgen 1.5(LVS,gate 級 match uniquely)|
| FPGA | icestorm+nextpnr-ice40・prjtrellis+nextpnr-ecp5・openFPGALoader(ICE40/ECP5 位元流 e2e)|
| 類比 | ngspice + SKY130 devices/models |
| 版圖資料 | klayout.db wheel + `-b/-r` shim・def2stream 全鏈・GDS 讀回 gate |
| 軟體 | **R0 組譯器 `tools/rvasm.py`**(RV32I/E,金值手推 + SERV 真機 e2e)→ 組語程式跑在 SERV/Ibex 上;binutils/GCC = can-have(§4)|
| 評測 harness | `tools/agentbench/`(verify/run/report/selftest、task.yaml 契約、public/private 隔離、validity 閘、預算 wall-clock、results 目錄)|

外部 mirror(pin + manifest,audit 獨立驗):`pdk-sky130`・`klayout wheel`・
asap7 trimmed fixture(core)。

## 2. HAVE — 真設計基線(離線閉環,雙平台綠)

| 基線 | 離線閉環 | 關鍵數字 |
|---|---|---|
| SERV(RV32E) | 綜合 → iverilog **執行程式** → ECP5 位元流 → STA → OpenROAD asap7 P&R(DRT 0)→ cocotb → formal | ~125 LUT / 2.1kGE;7 gates |
| Ibex(RV32IMC) | lint → Verilator 執行程式 → `read_slang` 綜合 → ORFS sky130hd P&R → GDS → **Magic DRC 0** | 12,537 cells;e2e 1113s;GDS 16.9MB(A6)|
| ORFS sky130hd/gcd | 套件工具鏈 synth→P&R→GDS + Magic DRC 0 + netgen LVS match | — |
| 軟體執行 | rvasm 產出 → SERV 真機跑(分支/負立即/lui/store)| dbus 0x100F 校驗 |

計數:verify **82 項** darwin 全綠(E4b gate 加入後 83,終驗進行中);
regression darwin 64 PASS / 0 FAIL(linux 66,斷網全測進行中);
audit-offline PASS(零網路路徑)。

## 3. HAVE — benchmark 離線覆蓋現況(誠實欄)

| benchmark | 工具層 | 題目層 |
|---|---|---|
| CLOSER 格式(自建) | **全齊**(ORFS sky130hd + Magic/netgen + KLayout shim)| 題目未建(AB3)|
| Analog Design Bench | **全齊**(ngspice + SKY130)| 題目未轉錄(AB4)|
| CVDP | **齊**(E4a variant 落地;完整鑑別/消解 = E4b 後半)| 題目未轉錄(E2;管線已設計)|

> 現況一句話:**工具鏈層已到位,題目層 = 0** — harness 自檢用的 demo 題
> (sum1to5)除外。第一個真題目集 = CVDP 分層樣本(E2)。

## 4. CAN-HAVE — 缺但可得(前置 + 取得路徑)

| 缺口 | 為何需要 | 取得路徑 | 前置 | 階段 |
|---|---|---|---|---|
| CVDP 題目轉錄 | 最流行開源 SV agent benchmark(783 題/13 類)| 鐵則 3 產生器(HF → committed taskpack)| E4 消解 | AB1b/AB2 |
| cocotb 2 完整鑑別+消解 | CVDP pin;variant 已裝 | fixtures 對照 → 差異歸類 → pin 決策 | — | E4b(進行中)|
| AB3 自建後端題包(α)| CLOSER 格式 = 全流程評測標竿;命中我們最強鏈 | 自建題目工程(ORFS 設計 + 注入違規 + 預算分級)| 無(工具全齊)| AB3 |
| Nangate45 | PlaceReasoner/TicTac 類後端題 | ORFS platforms 子集 → core(10MB;asap7 先例)| 無 | AB3 後 |
| LibreLane | TicTac/通用 flow 題 | slim 複製 → core 候選(split-plan #2)| klayout pin 對齊 | 後 |
| klayout CLI(B5) | 內附 DSL deck(.lydrc/.lylvs)+ AnalogLayoutWorld | external repo 源建 without-Qt(GPL-3.0+)| expat ✅ vendored | B5 |
| gdsfactory | AnalogLayoutWorld | wheel → external(orjson/pydantic-core 需 Rust)| repo 未開源 | 開源後 |
| VeriScope 60% 轉錄 | 驗證就緒度題型 | 同 CVDP 管線(CC BY 4.0)| — | AB1b 後 |
| binutils(D2)/GCC cross(D3)| C 程式編譯執行(RISC-V 軟體)| binutils ~25MB 進 core 候選;GCC = external optional | rvasm ✅ | D2/D3 |
| gf180 PDK | 第二開源 PDK | external mirror(比照 sky130)| — | 後 |

## 5. OUT-OF-WALL — 永不在離線牆內(明確放棄欄)

- **商用工具題**:Innovus/ICC2/Xcelium/Calibre(PDAgent vendor 題、CVDP Xcelium 題)。
- **LLM 評審權重**:VeriScope 的 40% 品質評審(只收 60% 功能面)。
- **私有題/reference**:ICLayout-Bench 73 私有題、CVDP held-out、任何 benchmark
  的 reference 解 — 永不進 repo(汙染防線;agentbench 有 grep 檢查)。
- **repo 未公開者**:CLOSER-Bench、AnalogLayoutWorld — 等公開或以格式自建,
  不逆向、不猜題。

## 6. 基線定義(什麼才算「Agent IC 自動化基線」成立)

1. **工具鏈**:兩平台 docker 斷網從源重建全綠(verify + regression 0 FAIL +
   audit PASS);平台基準檔 = `docs/regression-baseline-<os>-<arch>.md`。
2. **真設計**:至少兩顆真 CPU(SERV/Ibex)的離線閉環至 DRC 0 級證據。
3. **題目**:每個收錄 benchmark = 轉錄 taskpack(鐵則 3:來源快取 + 成品 commit,
   離線零觸網)+ **兩次 run 零差**(重現性)+ 分數檔進 docs/。
4. **隔離**:agent 產物一律 verifier 重算(自報不算);private 輸入 grep 汙染檢查。
5. **變更規則**:任何題目/工具變更後重跑,PASS→FAIL 一律視為迴歸(與
   `tools/baseline.sh` 同規);run 目錄記 toolchain sha + agent 版本。

## 7. 執行序(與 todo.md 對齊)

| 序 | 事 | 對應 |
|---|---|---|
| 1 | E4b:完整鑑別 → pin 決策 | §4 兩行 |
| 2 | E2:CVDP 分層樣本轉錄 → 全量可機判題 + 分數檔 | §4 第一行;AB2 驗收 |
| 3 | AB3:自建 CLOSER 格式後端題包 | §4 第三行 |
| 4 | B5 klayout CLI → AB4(ADB 轉錄)→ 其餘按 §4 表 | — |
