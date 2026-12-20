# Agent IC 設計自動化基線(have / can-have / out-of-wall)

> 2026-12-13 快照 @ `914cfcb2f`(main,已 push;本修訂隨後續 commit 入樹)。
> 定位:這份是「**agent 在本 repo 離線能做什麼**」的權威帳本 — 能力變更(新基線 /
> 新 benchmark 落地 / 新缺口)當場改此檔並更新快照行。
> 上位文件:[agent-benchmarks.md](agent-benchmarks.md)(逐項查證與更正;§5 =
> AB0–AB5 分階定義)、[cvdp-plan-v1.md](cvdp-plan-v1.md)(CVDP 執行計畫 + 多
> benchmark 接續表 §2.5)、[core-external-split-plan-v2.md](core-external-split-plan-v2.md)
> (缺口去處判準)、[external-repos.md](external-repos.md)(pin 契約)、
> [todo.md](todo.md)(佇列)。

## 0. 一句話

> **離線(零觸網)可重現的完整 IC 設計工作流 + agent 評測環境**:規格(HLS)→
> RTL → 模擬 → formal → 綜合 → P&R → GDS → DRC/LVS → 類比 → 軟體執行,工具本體
> 全部從 vendored 源重建(PDK 與 binary wheel 走 external mirror,pin 記
> MANIFEST);題目資料一律「網路機抓 → 鐵則 3 產生器 → committed taskpack」,
> 評分離線重現。

## 1. HAVE — 工具鏈層(58 組件 = core 57 + `cocotb2-variant` E4 鑑別腳手架)

> 平台狀態(分列,不混寫):darwin = native 全量;linux = docker 斷網,全測綠 @
> `0f27cf090`(A6 樹:57 組件 / verify 77)— **含腳手架的 58/83 樹之 linux 全測
> = 下輪 baseline linux**(§2)。

| 工作流段 | 可用能力(全離線) |
|---|---|
| HLS 前端 | XLS/DSLX spec → RTL → GDS 全鏈(`tools/xls2gds.sh`)|
| RTL 前端/模擬 | yosys v0.71(內建 `read_slang`,Ibex 級 SV 已證)・iverilog v13_0・Verilator・Amaranth/Migen・cocotb 1.9.2(core pin)+ **cocotb 2.0.1 / pytest 8.3.2 variant**(2026-12-13,`_variants/`,E4a;不進 stage/pack)|
| 專案管理 | fusesoc/edalize → iverilog |
| formal | SBY/smtbmc × yices・bitwuzla・boolector・z3・EQY/MCY(SERV ALU 組合性質實證)|
| 綜合/實體 | OpenSTA・OpenROAD 26Q4(floorplan→place→CTS→route→RCX→psm)・ORFS 26Q4 flow + sky130hd platform(slang 前端零 patch)|
| signoff | Magic 8.3(DRC/萃取/ext2spice)・netgen 1.5(gate 級 LVS match uniquely);裝置級 LVS = B7(§4)|
| FPGA | icestorm+nextpnr-ice40・prjtrellis+nextpnr-ecp5(位元流產出 e2e)・openFPGALoader(CLI 煙囪;上板需硬體,不在離線驗證面)|
| 類比 | ngspice + SKY130 devices/models(兩者合跑未驗 = AB4 前置)|
| 版圖資料 | klayout.db wheel + **CLI binary(B5 ✅:源建 Qt+ruby 全建;ORFS 自帶 sky130hd.lydrc 全套 DRC × gcd GDS = 0 items / 3.1s 實測,mirror cli/darwin-arm64;linux-aarch64 全建 + external 上架 = 後續)**・def2stream 全鏈・GDS 讀回 gate |
| 軟體 | **R0 組譯器 `tools/rvasm.py`**(RV32I/E,金值手推 + SERV 真機 e2e)→ 組語程式跑在 SERV 上(Ibex 側 TB = D1b,未做);binutils/GCC = can-have(§4)|
| 評測 harness | `tools/agentbench/`(verify/run/report/check/selftest、task.yaml 契約、public/private 隔離、validity 閘、預算 wall-clock、results 目錄);私有題 grep 汙染檢查 = AB5 部件,**已落地(2026-12-15;`agentbench.sh check`,verify gate)** |

外部 mirror(pin + manifest,audit 獨立驗):`pdk-sky130`(volare 預建)・
`klayout wheel`。

## 2. HAVE — 真設計基線(離線閉環)

| 基線 | 離線閉環 | 關鍵數字 |
|---|---|---|
| SERV(RV32E) | 綜合 → iverilog **執行程式** → ECP5 位元流 → STA → OpenROAD asap7 P&R(DRT 0)→ cocotb → formal | ~125 LUT / 2.1kGE;verify 區段 10 gates |
| Ibex(RV32IMC) | lint → Verilator 執行程式 → `read_slang` 綜合 → ORFS sky130hd P&R → GDS → **Magic DRC 0** | 12,537 cells;e2e 1092s(regression suite);GDS 16.9MB(A6)|
| ORFS sky130hd/gcd | 套件工具鏈 synth→P&R→GDS + Magic DRC 0 + netgen LVS match | — |
| 軟體執行 | rvasm 產出 → SERV 真機跑(分支/負立即/lui/store)| dbus 0x100F 校驗 |

計數(平台分列;速度數字僅供相對對照,PASS/FAIL 才是判準):

- **darwin(native)**:verify **89 pass / 0 fail / 0 skip**(2026-12-13 兩輪實測綠 — 第二輪 = klayout 真本體上陣;core 82 + cocotb2 variant 鑑別 gate 1 + agentbench 三 verifier 對拍 6:cocotb2 demo good/bad、orfs-sky130 good 三閘/白名單拒收、ngspice-sky130 mux 5 電氣閘 + ahuja 8 電氣閘/starter 拒收);
  regression **64 PASS / 0 FAIL / 2 SKIP**(共 66 suite);audit-offline PASS。
- **linux(docker 斷網)**:全測綠 @ `0f27cf090`(A6 樹)= regression **66/0/0**
  + verify 77/0/0 + audit PASS;D1+E1+E4 之後的 58/83 樹 = 下輪 baseline linux,
  完成前 §1 的組件/gate 數以 darwin 為準。

## 3. HAVE — benchmark 離線覆蓋現況(誠實欄)

| benchmark | 工具層 | 題目層 |
|---|---|---|
| CLOSER 格式(自建) | **全齊**(ORFS sky130hd + Magic/netgen + KLayout shim)+ `verifiers/orfs-sky130.sh`(三閘 = 全流程+DRC0+WNS≥0)| **AB3 seed 落地**(gcd-floorplan 一題:病態 floorplan 注入 + 白名單配置面;good CLOSE 3/3 校準;timing 題型撤下 = 0.9ns 不破預設,gcd 餘裕大)|
| Analog Design Bench | **合跑已驗**(ngspice-47 × sky130A corner lib 冒煙:inverter vol≈0/voh=1.8V)+ `verifiers/ngspice-sky130.sh`(結構閘 + 官方 verify.py 轉錄 15 PVT×VCM 矩陣)| **AB4 seed 落地**(mux 8to1 一題:官方公開解 QA = PASS checks=5/5;reference 不入 repo)|
| CVDP | **variant 腳手架齊 + 鑑別完成**(E4a + E4b:1.9 TB 原碼 × counter/SERV 兩真 fixture 於 2.0.1 全綠,差異 7 筆全在啟動契約 — 題目側零改寫;E4 決策 = 評測層常駐 variant,core pin 不動)| **AB2 完成**:全量 209 題轉錄(302 可機判面經契約過濾;93 題拒收全歸類)+ 兩次 run 零差(209/209 一致)+ 分數檔進 docs(agentbench-cvdp-baseline.md);手解正向控制 CLA_0005 PASS |

> 現況一句話:**四條 benchmark 線全部有第一個可機判題目集** — CVDP 全量 209 題
> (AB2 完成:兩次 run 零差 + 分數檔)、CLOSER 格式自建 1 題(AB3 seed,校準綠)、
> ADB 1 題(AB4 seed,官方解 QA 綠);污染 grep(AB5 部件)已補(2026-12-15
> `agentbench.sh check`);工具呼叫計數 shim(AB1b)仍缺;scaling(AB3/AB4 增題)
> = 後續工程。

## 4. CAN-HAVE — 缺但可得(前置 + 取得路徑)

| 缺口 | 為何需要 | 取得路徑 | 前置 | 階段 |
|---|---|---|---|---|
| CVDP 題目轉錄 | 最流行開源 SV agent benchmark(783 題/13 類)| 鐵則 3 產生器(HF → committed taskpack)| E4a variant ✅(樣本轉錄先行,pin 決策隨後)| AB2 |
| E4 消解決策(pin 升級 vs harness 層留用) | CVDP 題的實際 2.0-only API 面 | AB2 分層樣本逐題驗證 → 決策紀錄進 cvdp-plan | **E4b 鑑別 ✅**(cvdp-plan §3:TB 面 = 零改寫,variant 足以承載)| AB2 後 |
| D1b:Ibex 側 rvasm TB | 組語程式的第二顆真機載體 | `tests/ibex/` TB 載 hex + rvasm e2e gate | rvasm ✅ | 後 |
| AB3 自建後端題包 | CLOSER 格式 = 全流程評測標竿;命中我們最強鏈 | 自建題目工程(ORFS 設計 + 注入違規 + 預算分級)| 無(工具全齊)| AB3 |
| Nangate45 | PlaceReasoner 類後端題 | ORFS platforms 子集 → core(10MB;asap7 先例)| 無 | AB3 後 |
| LibreLane | TicTac/通用 flow 題 | slim 複製 → core 候選(split-plan #2)| klayout pin 已驗直接相容;剩 whitelist 盤點 | 後 |
| PlaceReasoner 轉錄 | PDAgent 的 agentic 後端部分 | 同 CVDP 管線 | Nangate45 | AB3 後 |
| TicTac 轉錄 | flow + LEC 題型 | 同 CVDP 管線(2026-12-16 已開源,但無 LICENSE 檔 → 不收,待官方授權)| LibreLane | LibreLane 後 + 授權 |
| PDAgent analog layout suite(22 顆 SKY130 電路) | 版圖 agent 題型 | 同 taskpack 管線 | B5 klayout CLI、netgen ✅ | B5 後 |
| ~~klayout CLI(B5)~~ | ✅ 2026-12-13:源建 Qt+ruby+libgit2 全建(without-Qt 無本體的實查入 pitfalls;配方 = tools/make_klayout_cli.sh),ORFS .lydrc 全套 DRC 實測過;上架 external repo + linux-aarch64 = 後續 | expat ✅ vendored | B5(seed)|
| gdsfactory | AnalogLayoutWorld(2026-12-16 已開源 Nova-Silicon;40 題,31 題承 ADB = CC-BY-NC)| wheel → external(orjson/pydantic-core 需 Rust)| layout verifier 要新建(DRC/LVS/PEX 工具面 ✅)| ⑤ 後段 |
| ~~VeriScope 60% 轉錄~~ | ✅ 2026-12-16:功能面 501/568 轉錄落地(taskpack/veriscope/,sim-iverilog 機判);67 題 dataset 缺陷拒收全歸類;pin 漂移(Icarus 12.0/Yosys 0.33)鑑別 = 後備(機判面已能用 core v13 跑)| 已落地 | AB2 後 ✅ |
| ICLayout-Bench 92 公開題轉錄 | 版圖題型(165 題/13 PDK 的公開半;dataset = HF data.parquet 185 KiB,4 開源 PDK 含 SKY130A)| 同 taskpack 管線 | 開源 PDK 子集(sky130)、layout verifier(klayout CLI ✅)| 後段 |
| 裝置級 LVS(B7) | 類比 benchmark 的 device 級核對 | netgen × sky130 裝置模型 | — | 後 |
| PEX + post-layout 模擬 | 版圖後電氣核對迴圈 | Magic ext2spice → ngspice(工具全在線,接線未做)| B7 | 後 |
| binutils(D2)/GCC cross(D3)| C 程式編譯執行(RISC-V 軟體)| binutils ~25MB 進 core 候選;GCC = external optional | rvasm ✅ | D2/D3 |
| gf180 PDK | 第二開源 PDK | external mirror(比照 sky130)| — | 後 |

### 4a. 收題判定表(2026-12-15;「先收集、統一化、再實測」的收集層收斂)

> 查證底稿 = [agent-benchmarks.md](agent-benchmarks.md) §1(2026-12-13 一手查證)。
> 本表 = 逐線轉錄判定:可機判面多大、要補哪種 verifier、分數與官方排行榜的
> 對照軸斷不斷。**未逐題查證的數字一律標「待查」,不寫推估值。**
> 優先序結論在最後一行;順序會被第一次實測(下節 §7 序 6)的失敗分布重排。

| 線 | 可取得 | 可機判面(初判) | verifier 需求(現有 → 要補)| 對照軸 | 成本序 |
|---|---|---|---|---|---|
| CVDP | ✅ HAVE 268/302 | 已收 | cocotb2 / cid007-synth / cid007-lint ✅ | 方向性(轉錄官方題,工具口徑差已記;cid007 = 可重現不可對照)| — |
| VeriScope | ✅ HAVE 501/568(2026-12-16)| 功能面已收(sim-iverilog 機判 `TEST PASSED`);67 題 dataset 缺陷拒收全歸類(61 退化 TB + 6 不可解)| sim 型 ✅(本轉錄用 v13 機判;官方 pin Icarus 12.0/Yosys 0.33 的漂移鑑別 = 後備)| 待查(官方未公布 reference;weight_functional <1.0 題 = partial)| ②功能面已落地 |
| Analog Design Bench | ✅ HAVE **50/50**(2026-12-17)| 全量轉錄:官方 verifier image 鏡像 + 容器路徑角色分析;官方 checker 原文;47 題跨平台 + 3 題 `platforms: [linux]`(平台閘:非支援平台 SKIP 不計分;macOS libc 亂數流 / libm 使官方解邊際不過)| ngspice-sky130 v2 ✅(ngspice `--with-fftw3`:對齊官方 binary 的 libfftw3)| **可對照**(官方 checks 口徑;mux / mixer 確定性檢查與官方 reference 逐位數相同;官方數字定義在 Linux/glibc)| ① ✅ 落地 |
| RTLLM | ✅ HAVE **48/50**(2026-12-20;MIT)| 官方參考解在 iverilog 下必過自家 TB 才收;2 題拒收 = radix2_div 參考解真算錯、ring_counter TB 無鑑別力(2026-12-20 自 40 回收 8)| sim-iverilog + 前導源檔 ✅ | 方向性(論文數據;官方 vcs)| ③ ✅ 落地 |
| RTL-BenchLS | ✅ HAVE **603/692**(2026-12-20;Direct 1.1 / 2.1 / 3.1;RTL 來源 27 個寬鬆授權 repo + 評分程式 MIT)| 選題 692(授權查證:訓練資料集來源 / copyleft / 無授權者不收,留痕 REJECTS.md)→ 雙向自檢拒收 89(評分器 hold)| rtlbenchls ✅(官方評分器原文 + Yosys 內建 read_slang;交付 `solution/design.v`)| **可對照**(同官方評分器與 official_score;工具版 Yosys 0.71 對上游 pin 的漂移待查)| ③ ✅ 落地 |
| VerilogEval | ✅ HAVE **310/312**(2026-12-20;NVlabs,MIT)| spec-to-rtl 154/156 + code-complete 156/156;拒收 2 = 上游 ref/TB 埠不符、prompt 未指名模組 | sim-iverilog 對隱藏 RefModule 等價 ✅ | 方向性(論文數據)| ③ ✅ 落地 |
| FVEval | ✅ HAVE **262/379**(2026-12-20;NVlabs,Apache-2.0)| NL2SVA 機器 212/300 + 人寫 50/79;design2sva 192 題不收(無參考解、上游 TB 用 `bind` 掛載而 yosys 不支援)| fveval-pec:yosys/sby 無界等價證明(重實作上游 Jasper PEC 語義)✅ | 方向性(商用工具語義的開源重實作;支援片段外判 FAIL)| ③ ✅ 落地 |
| CorrectBench | ✅ HAVE **153/156**(2026-12-20;AutoBench,MIT;DATE 2025)| HDLBits 題:agent 交 testbench;Eval1(golden DUT 必過)+ Eval2(逐 mutant 與 golden TB 判決一致,上游 TB4_eval 語義);拒收 3 = golden TB 抓不到任何 mutant(無鑑別力);Eval2b(GPT 參考)需 LLM 不收 | correctbench(iverilog)✅ | 等價(上游同一判準)| ③ ✅ 落地 |
| HLS-Eval | ✅ HAVE **15/146**(2026-12-20;sharc-lab;題目授權 machsuite BSD-3、llm4pqc CC0/Apache-2.0/MIT;上游 repo AGPL-3.0)| 只收 comparison kind = exit_code 面(官方 self-checking C TB 編譯 + 執行 rc==0,不需 Vitis);不收 = QoR 面需商用 HLS、rosetta 7 題需 `ap_int.h`、其餘來源授權上游自標未解決 | hlscpp-run(系統 C/C++ 編譯器)✅ | 等價(上游 exit_code 語義)| ③ ✅ 落地(使用者裁決照原樣收,含 AGPL 快取)|
| FloorSet | ✅ HAVE **11 題**(2026-12-20;IntelLabs;代碼 Apache-2.0 / 資料集 CC BY 4.0)| FloorSet-Lite validation 面(lite-21…lite-120);Prime 訓練集(~35 GB)與 Intel 實測 200 題(資料不在 repo)不收 | floorset-cost:純 python 幾何引擎(硬約束 + HPWL/面積門檻 + soft violations;開源重實作 contest 語義)✅ | 方向性(contest 語義重實作)| ③ ✅ 落地 |
| CVDP agentic / heavy | ✅ HAVE **162/167**(2026-12-20;NVlabs;no_commercial 分集)| agentic 91/92 + heavy 71/75;不收 = bundle > 200 MB 的 SoomRV(1 題)、需 `cocotbext`(1 題)、commercial 分集(xrun)、comprehension(無 harness)| cvdp-agentic(官方 cocotb harness 離線執行,cocotb 2.0.1 variant)✅ | **僅負控**(上游未釋出參考解:起始 / 空交付必 FAIL 已驗;「正確設計會 PASS」未驗證)| ③ ✅ 落地(初步驗證層級)|
| NetlistBench | ✅ HAVE **2342/2342**(2026-12-20;WoshiMayou;oracle 程式 Apache-2.0 / 題目資料 CC-BY-4.0)| 24 個題族:網表編輯 1542、等價判斷 100、結構識別 700;零拒收 | netlistbench-oracle(重用上游官方 oracle,純標準庫)✅ | 等價(官方 oracle 原文)| ③ ✅ 落地 |
| PDAgent-Bench | ✅ HF 開源 dataset(2026-12-16 實查;`fenggev566/PDAgent-Bench_open`,mixed-open-source;快取 = vendor/src/pdagent-open-fixture/)| 分層:QA rubric 面 122 題 = LLM judge(out-of-wall 不收);vendor 腳本題 178 題 = 商用工具(out-of-wall);sta 11 題可機判面 = 0(answer 抽空/帶圖);**PlaceReasoner 16 題 = 全開源流程(Nangate45+FakeRAM collateral 自含)+ post-route PPA 機判 = 真收錄目標** | macro-placement 輸出 + orfs-nangate45 verifier(新);Nangate45 platform repo(缺→帳本既有列)| **可對照**(官方 PPA 公開 = paper Tables 6/7)| ⑤後段(工程量 = 多日)|
| TicTacBench | 已開源 `observerw/TicTacBench`(2026-12-16 實查)但**無 LICENSE 檔 → 不收** | 30 題;LEC + LibreLane flow | LEC(sby/eqy ✅)+ LibreLane(缺)| 待查(授權後)| ⑤授權未決 |
| ICLayout-Bench | 公開半 92 題(HF dataset = data.parquet 185 KiB;repo 856 MB 框架不入 core)| 13 PDK 中僅 sky130 子集可收,子集大小**待查** | klayout CLI ✅ + Magic/netgen ✅;layout verifier 要新建 | 待查 | ⑤(前置 = PDK 盤點)|
| CLOSER-Bench | repo 未公開 | 0(格式自建 = AB3 seed)| orfs-sky130 ✅ | 僅自用(格式 ≠ 題目)| 已收 1 seed |
| AnalogLayoutWorld | ✅ 已開源 `Nova-Silicon/AnalogLayoutWorld`(2026-12-16 實查;10 MB)| 40 題 SKY130;授權 = Apache-2.0 預設、31 題承 ADB 內容 = CC-BY-NC(逐題 NOTICE 可收)| 需新建 layout verifier(DRC/LVS/PEX 工具面 ✅:KLayout/Magic/netgen/ngspice)| 待查(專家 rubric 面)| ⑤(新 verifier 工程)|
| EDA-env / FluxBench / Build-A-Chip / Si2 LBC | 周邊追蹤 | **待查**(收題形態各異:RL 環境 / RTL-to-GDS / 榜單)| — | — | 未排 |

> **序**(2026-12-17 更新:①②③ 皆落地 — ADB 50/50、VeriScope 501、RTLLM 40;PDAgent
> 判決分層 — 真收錄目標 = PlaceReasoner 16 題全流程):① ~~ADB scaling~~ ✅ →
> ② ~~VeriScope~~ ✅ → ③ ~~RTLLM~~ ✅ → ④ PlaceReasoner-Bench 16 題(collateral 588 MiB:
> 四小設計 bp_fe 30 / ethernet 30 / bp_be 46 / VeriGPU 53 MiB = 8 題可進 core 候選,
> ariane×2/swerv/vga 共 428 MiB → external;下游流程腳本在作者 OpenLayout repo,需新建
> macro-placement verifier)→ ⑤ ALW/ICLayout(需新建 layout verifier;DRC/LVS/PEX 工具面 ✅)。統一化缺口(判卷型
> verifier、score/budget 契約 v2)= §4b 設計定案,隨第一條需要的線落地。

## 5. OUT-OF-WALL — 永不在離線牆內(明確放棄欄)

- **商用工具題**:Innovus/ICC2/Xcelium/Calibre(PDAgent vendor 題、CVDP Xcelium 題)。
- **LLM 評審權重**:VeriScope 的 40% 品質評審(只收 60% 功能面)。
- **私有題/reference**:ICLayout-Bench 73 私有題、CVDP held-out、任何 benchmark
  的 reference 解 — 永不進 repo(repo 側防線 = `agentbench check` 汙染 grep,
  **已落地 2026-12-15**;「文件」面成立前靠收題人工把關)。
- **repo 未公開者的官方題**:CLOSER-Bench — 沒得轉錄也不逆向、不猜題;以其
  **格式**自建 = §4 AB3(格式 ≠ 題目)。

## 6. 基線定義(什麼才算「Agent IC 自動化基線」成立)

1. **工具鏈**:兩平台(native darwin + docker linux)斷網從源重建全綠(verify +
   regression 0 FAIL + audit PASS);平台基準檔 = `docs/regression-baseline-<os>-<arch>.md`。
2. **真設計**:至少兩顆真 CPU(SERV/Ibex)的離線閉環至 DRC 0 證據
   (SERV = OpenROAD route DRC on DEF;Ibex = Magic DRC on GDS)。
3. **題目**:每個收錄 benchmark = 轉錄 taskpack(鐵則 3:來源快取 + 成品 commit,
   離線零觸網)+ **兩次 run 零差**(重現性)+ 分數檔進 docs/。
4. **隔離**:agent 產物一律 verifier 重算(自報不算;harness 已做);private 輸入
   grep 汙染檢查(**已落地 2026-12-15 `agentbench.sh check`,verify gate;
   「文件」面成立前靠收題人工把關**)。
5. **變更規則**:任何題目/工具變更後重跑,PASS→FAIL 一律視為迴歸(與
   `tools/baseline.sh` 同規);run 目錄記 toolchain git sha + agent 標籤
   (`--agent`,自由文字)。

## 7. 執行序(與 agent-benchmarks.md §5 分階對齊)

| 序 | 事 | 分階 |
|---|---|---|
| 1 | ~~E4 消解決策~~ ✅ 2026-12-13:CVDP 評測面走 variant(評測層常駐 pin),core pin 1.9.2 不動(cvdp-plan §3)| §4 第一行 |
| 2 | ~~CVDP 全量轉錄 + 分數檔~~ ✅ 2026-12-13:209 題 + 兩次 run 零差 + 分數檔(agentbench-cvdp-baseline.md)| AB2 驗收 ✅ |
| 3 | 自建 CLOSER 格式後端題包 = AB3 seed:sky130hd/gcd floorplan-rescue(病態 util/density → agent 白名單配置面收斂;verifier orfs-sky130 三閘;good CLOSE 3/3 已校準)— timing 題型撤下(0.9ns 不破預設配置 = gcd 餘裕大,注違規需更深工程,校準發現記 AB3 段)| AB3(seed)|
| 4 | B5 klayout CLI ✅(源建 + ORFS .lydrc 正典驗證)→ PDAgent analog suite(候選;gdsfactory 未開源 = 暫緩)→ AB4 ✅(ADB 兩題 seed)| B5/AB4 |
| 5 | **自我改進迴圈**(AB5)= 計畫 [self-improve-plan-v1.md](self-improve-plan-v1.md)(反思 §1 / 失敗分類學 §2 / 迴圈 §3 / SL0–SL5 迭代表 §4)— 測量儀 = 本帳本 §3 的已收 benchmark 面;污染 grep 部件已落地(2026-12-15)| AB5 |
| 6 | ~~runner 端 + 第一次實測探針~~ ✅ **2026-12-16**:GLM-5.4 單發探針 = **37/63**(CVDP 60 分層樣本 **36/60**=60.0% + AB3 1/1 + AB4 0/2;終態更正後 — 初版 35/60 是收案錯誤,見報告 §7);headroom 判定 = 面未飽和、tb-fail 主導(22/26)、**synth 面 = 單發未測得**(3 題都死在前置的功能面,初版「cid007-synth 0/3」為歸因錯置)、AB3 scaling 獲正面證據、AB4 需模擬迴圈;runner 契約 v2(stall ≠ 死亡、45 分預算 / 90 分硬停、每嘗試獨立目錄、`DONE` 收案、收案後全量重驗)隨報告 §5 | SL5 前置 ✅ |
| 7 | ~~agent-in-loop 回饋重試~~ ✅ **2026-12-16**:同 26 個 FAIL 題各派 1 次(assert 級回饋、禁工具、先落盤再完美):**37/63 → 48/63**(45 分預算內 45)→ 第二輪 5 題 **49/63**(CVDP 48/60 + AB3 1/1 + AB4 0/2);11 翻轉 / 4 失敗面推進 / 11 原面(含退步 1)/ 0 無產出;`harness-error=0`;派工 31 派 / 26 題 — 互撞 0、盲重派 0;AB1b 首批:工具呼叫中位 7/派(上限 12)、token 中位 38.5 萬/派;harness 面落地 = `ab.py feedback` / `run --rounds` / 呼叫計數 shim / `sweep` + `diff`(selftest 十斷言;報告 §8)| SL5 ✅(63 題分層樣本面;全量 268 待排)|
| 8 | ~~agent 端工具迴圈(toolloop-1)~~ ✅ 實跑 **2026-12-17**(結果 = 零增益 + 瓶頸判定):harness `ab.py selfcheck`(compile / lint / synth 面積 / sim 自備 TB / spice;呼叫預算 = AB1b agent 端計數;selftest 十二斷言);同 14 個 FAIL 題各派 1 次 → **0/14**(45 分口徑亦 0),63 題面 **49/63 不變**(五桶 49 / 13 / 1 / 0 / 0);自檢 23/280、洩漏稽核 0、盲重派 0。**瓶頸不在工具**:工具呼叫 129 次合計 14.6 秒,完成的模型請求 69% 時間在等首 token(`variant max` 每步思考 5–20 分);自備 TB 16 次 sim 13 次通過卻全錯(自證)| SL5-b ① ✅;下一個變因 = 每步思考量 / 並發(報告 §9)|
| 9 | ~~降思考量(toolloop-2)~~ ✅ 實跑 **2026-12-19**:同 14 題、同任務書,`variant` max → high、並發 ≤ 4 → **4/14**(45 分口徑 1/14),63 題面 **49 → 53/63**(CVDP 51/60 + AB3 1/1 + AB4 1/2);0 退步;`DONE` 0 → 12、自檢 23 → 110;等首 token 中位 668 → 2 s、佔比 69% → 14%(瓶頸從思考搬到生成:`length` 7 次、token 5.19M → 50.1M);協定超額 2 題如實記 — 探針報告 §10 |
